"""Operações DBA delimitadas; sem alteração de contas MySQL ou restauro automático."""
from pathlib import Path
from hashlib import sha256
from datetime import datetime
from uuid import uuid4
import subprocess

BASE = Path(r"C:\ASBD\MySQLClinica")
BIN = Path(r"C:\Program Files\MySQL\MySQL Server 8.0\bin")
BACKUPS = BASE / "backups"
SCHEMAS = ("gestao_clinica", "clinica_seguranca", "clinica_dba")
PRIORIDADES = ("BAIXA", "MEDIA", "ALTA", "CRITICA")
ESTADOS_INCIDENTE = ("ABERTO", "EM_ANALISE", "RESOLVIDO", "ENCERRADO")

def autorizar(sessao, permissao):
    if sessao.perfil != "DBA":
        raise PermissionError("Operação reservada ao DBA.")
    sessao.exigir_permissao(permissao)

def texto(valor, limite, obrigatorio=True):
    valor = valor.strip()
    if (obrigatorio and not valor) or len(valor) > limite:
        raise ValueError(f"Texto {'obrigatório, ' if obrigatorio else ''}máximo {limite} caracteres.")
    return valor or None

def validar_incidente(titulo, descricao, prioridade):
    if prioridade not in PRIORIDADES:
        raise ValueError("Prioridade inválida.")
    return texto(titulo, 150), texto(descricao, 4000), prioridade

def validar_estado(estado, solucao):
    if estado not in ESTADOS_INCIDENTE:
        raise ValueError("Estado inválido.")
    return estado, texto(solucao, 4000, estado in ("RESOLVIDO", "ENCERRADO"))

def executar(sessao, permissao, sql, args):
    autorizar(sessao, permissao)
    with sessao.conexao.cursor() as c:
        c.execute("SELECT @@port")
        if c.fetchone()[0] != 3307:
            raise RuntimeError("Instância incorreta; operação cancelada.")
        c.execute(sql, args)
        return c.rowcount

def criar_incidente(sessao, titulo, descricao, prioridade):
    vals = validar_incidente(titulo, descricao, prioridade)
    return executar(sessao, "INCIDENTES_GERIR",
        "INSERT INTO clinica_dba.incidentes (usuario_id,titulo,descricao,prioridade) VALUES (%s,%s,%s,%s)",
        (sessao.usuario_id, *vals))

def alterar_incidente(sessao, incidente_id, estado, solucao):
    estado, solucao = validar_estado(estado, solucao)
    return executar(sessao, "INCIDENTES_GERIR",
        "UPDATE clinica_dba.incidentes SET estado=%s, solucao=%s, "
        "data_resolucao=CASE WHEN %s IN ('RESOLVIDO','ENCERRADO') "
        "THEN COALESCE(data_resolucao,CURRENT_TIMESTAMP) ELSE NULL END "
        "WHERE incidente_id=%s", (estado, solucao, estado, incidente_id))

def registar_monitorizacao(sessao, cpu, ram, disco, conexoes):
    vals = tuple(round(float(x), 2) for x in (cpu, ram, disco))
    if not all(0 <= x <= 100 for x in vals) or int(conexoes) < 0:
        raise ValueError("Indicadores inválidos.")
    return executar(sessao, "MONITORIZAR",
        "INSERT INTO clinica_dba.monitorizacao "
        "(usuario_id,cpu_percentagem,memoria_percentagem,disco_percentagem,conexoes_ativas,estado_servico) "
        "VALUES (%s,%s,%s,%s,%s,'ATIVO')", (sessao.usuario_id, *vals, int(conexoes)))

def hash_ficheiro(caminho):
    h = sha256()
    with caminho.open("rb") as f:
        for bloco in iter(lambda: f.read(1024 * 1024), b""):
            h.update(bloco)
    return h.hexdigest()

def ficheiro_backup(caminho, raiz=BACKUPS):
    p = Path(caminho).resolve(strict=True)
    r = raiz.resolve(strict=True)
    if not p.is_relative_to(r) or not p.is_file():
        raise ValueError("Ficheiro fora da pasta de backups autorizada ou não é um ficheiro.")
    return p

def verificar_backup(caminho, esperado, raiz=BACKUPS):
    if not esperado or len(esperado) != 64 or any(c not in "0123456789abcdefABCDEF" for c in esperado):
        raise ValueError("O registo não contém um SHA-256 válido.")
    p = ficheiro_backup(caminho, raiz)
    atual = hash_ficheiro(p)
    return atual.lower() == esperado.lower(), atual

def argumentos_mysql():
    return ["--login-path=clinica_backup", "--host=127.0.0.1", "--port=3307",
            "--protocol=TCP", "--ssl-mode=VERIFY_IDENTITY", f"--ssl-ca={BASE / 'certs' / 'ca.pem'}"]

def executar_backup():
    """Cria um dump lógico dos três schemas. Não restaura nem apaga ficheiros existentes."""
    BACKUPS.mkdir(parents=True, exist_ok=True)
    nome = "clinica_" + datetime.now().strftime("%Y%m%d_%H%M%S") + "_" + uuid4().hex[:8] + ".sql"
    pasta = BACKUPS / "aplicacao"
    pasta.mkdir(exist_ok=True)
    destino = pasta / nome
    temporario = pasta / (nome + ".partial")
    # Confirmar explicitamente a instância através da mesma conta de backup.
    check = subprocess.run([str(BIN / "mysql.exe"), *argumentos_mysql(),
        "--batch", "--skip-column-names", "--execute=SELECT @@port"],
        capture_output=True, text=True, timeout=20, check=False)
    if check.returncode or check.stdout.strip() != "3307":
        raise RuntimeError("A conta clinica_backup não confirmou a porta 3307. Verifique login-path e TLS.")
    with temporario.open("xb"):
        pass
    try:
        res = subprocess.run([str(BIN / "mysqldump.exe"), *argumentos_mysql(),
            "--single-transaction", "--routines", "--triggers", "--events", "--no-tablespaces",
            "--set-gtid-purged=OFF", f"--result-file={temporario}", "--databases", *SCHEMAS],
            stdout=subprocess.DEVNULL, stderr=subprocess.PIPE, timeout=1800, check=False)
        if res.returncode or not temporario.stat().st_size:
            detalhe = res.stderr.decode("utf-8", errors="replace")[:1000]
            raise RuntimeError("mysqldump não concluiu. " + detalhe)
        digest = hash_ficheiro(temporario)
        tamanho = temporario.stat().st_size
        # Nome imprevisível e exclusivo; nunca substituir um backup anterior.
        if destino.exists():
            raise FileExistsError(destino)
        temporario.rename(destino)
        return nome, str(destino), tamanho, digest
    except Exception:
        temporario.unlink(missing_ok=True)
        raise

def registar_backup(sessao, resultado):
    nome, caminho, tamanho, digest = resultado
    return executar(sessao, "BACKUP_GERIR",
        "INSERT INTO clinica_dba.registo_backups "
        "(usuario_id,nome_backup,tipo_backup,caminho_ficheiro,tamanho_bytes,checksum_sha256,estado) "
        "VALUES (%s,%s,'COMPLETO',%s,%s,%s,'SUCESSO')",
        (sessao.usuario_id,nome,caminho,tamanho,digest))

def registar_restauro(sessao, backup_id, estado, observacoes):
    if estado not in ("SUCESSO", "FALHA"):
        raise ValueError("Resultado inválido.")
    return executar(sessao,"RESTAURO_GERIR",
        "INSERT INTO clinica_dba.registo_restauros (backup_id,usuario_id,destino,estado,observacoes) "
        "VALUES (%s,%s,'MySQLClinicaRecovery:3308',%s,%s)",
        (backup_id,sessao.usuario_id,estado,texto(observacoes,4000)))

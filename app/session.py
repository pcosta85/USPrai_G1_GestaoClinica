
from dataclasses import dataclass, field
from typing import Any


@dataclass
class Sessao:

    usuario_id: int
    nome: str
    username: str
    perfil: str
    conexao: Any

    permissoes: set[str] = field(
        default_factory=set
    )

    def tem_permissao(self, permissao):

        return permissao in self.permissoes

    def exigir_permissao(self, permissao):

        if not self.tem_permissao(permissao):

            raise PermissionError(
                "Operação não autorizada."
            )

    def terminar(self):

        if self.conexao:

            try:

                if self.conexao.is_connected():
                    self.conexao.close()

            finally:

                self.conexao = None
                self.permissoes.clear()

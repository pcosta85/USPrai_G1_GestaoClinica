USE gestao_clinica;

INSERT INTO pagamentos (fatura_id, valor, metodo_pagamento, estado, referencia) VALUES
(1, 1500.00, 'DINHEIRO', 'CONFIRMADO', 'REF-002'),
(1, 2000.00, 'TRANSFERENCIA', 'ANULADO', 'REF-003'),
(1, 4500.00, 'TRANSFERENCIA', 'CONFIRMADO', 'REF-004'),
(1, 1200.00, 'CARTAO', 'CONFIRMADO', 'REF-005'),
(1, 5000.00, 'TRANSFERENCIA', 'CONFIRMADO', 'REF-006'),
(1, 800.00, 'DINHEIRO', 'ANULADO', 'REF-007'),
(1, 3200.00, 'TRANSFERENCIA', 'CONFIRMADO', 'REF-008'),
(1, 2750.00, 'CARTAO', 'ANULADO', 'REF-009'),
(1, 6100.00, 'TRANSFERENCIA', 'CONFIRMADO', 'REF-010');

EXPLAIN ANALYZE
SELECT pagamento_id, fatura_id, valor, data_pagamento
FROM pagamentos
WHERE metodo_pagamento = 'TRANSFERENCIA'
  AND estado = 'CONFIRMADO'
  AND valor >= 3000.00;
  
  CREATE INDEX idx_pagamento_metodo_estado_valor
ON gestao_clinica.pagamentos (metodo_pagamento, estado, valor);


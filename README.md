# Solar Mais — Salesforce CRM

Implementação Salesforce do projeto integrador **Solar Mais**, desenvolvida para registrar visitas técnicas, estimar oportunidades comerciais e dar visibilidade aos gestores sobre o funil de vendas.

O projeto foi construído como um Salesforce DX project na API 68.0 e está organizado no pacote padrão `force-app/main/default`.

## Contexto do projeto

A Solar Mais atende pedidos de visita técnica recebidos pelo WhatsApp. Antes da implementação, os registros eram feitos manualmente e não havia controle confiável de status, valor estimado ou andamento comercial.

Esta solução disponibiliza um aplicativo Lightning para:

- cadastrar visitas técnicas vinculadas a Contas e Contatos;
- calcular automaticamente o valor estimado;
- validar dados e agendamentos;
- criar automaticamente tarefas e oportunidades;
- acompanhar visitas em relatórios e painel;
- reduzir duplicidade de agendamentos;
- oferecer uma consulta de visitas diretamente na página da Conta.

## Funcionalidades implementadas

### 1. Modelagem de dados

Foi criado o objeto personalizado `Visita_T_cnica__c` com os seguintes campos:

| Campo                 | Tipo              | Uso                                          |
| --------------------- | ----------------- | -------------------------------------------- |
| Conta                 | Pesquisa          | Conta que solicitou a visita                 |
| Contato               | Pesquisa          | Contato relacionado à visita                 |
| Data da visita        | Data              | Data do agendamento ou realização            |
| Status                | Lista de opções   | Solicitada, Agendada, Concluída ou Cancelada |
| Tipo de imóvel        | Lista de opções   | Residencial ou Comercial                     |
| Consumo mensal (kWh)  | Número            | Consumo informado pelo cliente               |
| Aprovada pelo cliente | Caixa de seleção  | Indica interesse aprovado                    |
| Valor estimado (R$)   | Fórmula monetária | `Consumo mensal (kWh) × R$ 25`               |

Regras de validação:

- o consumo mensal deve ser maior que zero;
- uma visita com status `Agendada` não pode usar uma data anterior a hoje.

Exemplo: 400 kWh gera um valor estimado de R$ 10.000.

### 2. Segurança

O conjunto de permissões `Tecnico_Solar_Mais` concede ao técnico acesso ao aplicativo, às abas e ao objeto de visitas.

O campo `Valor_estimado_R__c` não possui permissão de leitura ou edição para o conjunto de permissões do Técnico, mantendo a informação protegida em nível de campo. O administrador continua com acesso ao campo e aos demais registros.

### 3. Automação com Flow

O Flow acionado por registro `Automacao_Visita_Tecnica` executa-se após a criação ou atualização de uma visita.

- quando o status é `Agendada`, cria uma tarefa relacionada à visita;
- quando o status é `Concluída` e `Aprovada pelo cliente` está marcado, cria uma oportunidade vinculada à Conta;
- o valor da oportunidade recebe o `Valor_estimado_R__c`;
- a oportunidade usa `Prospecting` como estágio inicial.

O Flow após salvar foi configurado para reconhecer alterações relevantes de status e aprovação.

### 4. Interface Lightning

O aplicativo **Solar Mais** inclui Contas, Contatos, Visitas Técnicas, Oportunidades, Tarefas, Relatórios e Painéis.

A interface também inclui:

- página Lightning de registro da Visita Técnica;
- Path de status `Status da Visita`;
- lista `Visitas da Semana`, com registros de hoje até os próximos sete dias;
- ação rápida `Gerar E-mail IA`;
- componente LWC `visitasTecnicasConta` na página da Conta;
- contagem de visitas e soma do valor estimado no componente LWC.

### 5. Relatórios e painel

Os relatórios instalados são:

- `Visitas Técnicas por Status`;
- `Visitas por Tipo de Imóvel`.

O painel **Painel Solar Mais** apresenta:

- visitas técnicas por status;
- valor estimado por tipo de imóvel;
- valor estimado total;
- consumo total em kWh;
- total de visitas.

### Bônus implementados

#### Apex

O trigger `VisitaTecnicaTrigger` impede que existam duas visitas `Agendada` para a mesma Conta na mesma data.

A validação cobre:

- registros já existentes;
- atualizações que geram conflito;
- duplicidades dentro do mesmo lote;
- registros com outro status, que não são bloqueados.

Há testes Apex para os cenários de duplicidade e atualização.

#### LWC

O componente `visitasTecnicasConta` consulta as visitas da Conta por meio de `VisitasContaController`, respeitando `WITH USER_MODE`, e mostra:

- data da visita;
- tipo de imóvel;
- consumo;
- status;
- valor estimado;
- totais da Conta.

#### Agentforce

Foi criado o template de prompt `Email_Confirmacao_Visita_Solar_Mais`, usado por um Flow de tela para gerar uma confirmação de visita personalizada com os dados da visita.

## Estrutura do projeto

```text
force-app/main/default/
├── applications/       Aplicativo Solar Mais
├── aura/               Recursos Aura
├── classes/            Classes Apex e testes
├── dashboards/         Painel Solar Mais
├── flexipages/         Páginas Lightning
├── flows/              Automações e geração de e-mail por IA
├── genAiPromptTemplates/ Prompt Agentforce
├── layouts/            Layout da Visita Técnica
├── lwc/                Componente de visitas da Conta
├── objects/            Objeto, campos, regras e listas
├── pathAssistants/     Path de status
├── permissionsets/     Permissões do técnico
├── quickActions/       Ação rápida de e-mail
├── reports/            Relatórios de visitas
├── tabs/               Aba do objeto personalizado
└── triggers/           Regra Apex de agendamento
```

O script `scripts/apex/popularDados.apex` cria dados de demonstração para os relatórios e painel.

## Pré-requisitos

- Salesforce CLI;
- VS Code com Salesforce Extension Pack;
- uma org Salesforce autorizada;
- permissão para implantar metadata;
- Dev Hub habilitado apenas para uso de scratch org.

## Configuração e implantação

Autentique uma org:

```bash
sf org login web
```

Confira as configurações do projeto:

```bash
sf project org display
```

Implante o metadata:

```bash
sf project deploy start
```

Para criar uma scratch org:

```bash
sf org create scratch --definition-file config/project-scratch-def.json --set-default --alias solar-mais
```

Depois, implante o projeto:

```bash
sf project deploy start --target-org solar-mais
```

Para executar o script de dados de demonstração, abra o script no Salesforce Developer Console ou execute via Salesforce CLI:

```bash
sf apex run --file scripts/apex/popularDados.apex --target-org solar-mais
```

## Testes

Execute os testes Apex:

```bash
sf apex run test --test-level RunLocalTests --wait 10
```

Execute o lint dos componentes:

```bash
npm run lint
```

Execute os testes unitários do LWC:

```bash
npm test
```

Valide a formatação:

```bash
npm run prettier:verify
```

Os testes Apex cobrem o controle de duplicidade de agendamento e o controlador usado pelo componente LWC.

## Uso

1. Abra o aplicativo `Solar Mais`.
2. Crie ou selecione uma Conta.
3. Crie uma Visita Técnica vinculada à Conta e, opcionalmente, a um Contato.
4. Informe a data, o consumo mensal, o tipo de imóvel e o status.
5. Ao agendar a visita, confirme o registro e verifique a tarefa criada pelo Flow.
6. Ao concluir uma visita aprovada pelo cliente, verifique a oportunidade criada.
7. Consulte a lista `Visitas da Semana`, o Painel Solar Mais e o componente na página da Conta.

## Recursos do repositório

- `sfdx-project.json`: definição do pacote e API do projeto;
- `config/project-scratch-def.json`: definição da scratch org;
- `scripts/apex/popularDados.apex`: massa de dados para demonstração;
- `scripts/soql/account.soql`: exemplo de consulta SOQL;
- `Relatório.pdf`: relatório/documentação entregue no projeto.

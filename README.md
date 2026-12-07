# workflow-call

`workflow_call` é o evento do GitHub Actions que permite reutilizar um workflow em outros workflows. O arquivo reutilizável declara `on: workflow_call`, e o workflow chamador aponta para ele com `uses` dentro de um job. [Documentação do GitHub Actions](https://docs.github.com/en/actions/how-tos/reuse-automations/reuse-workflows)

Neste repositório, o [`main.yaml`](.github/workflows/main.yaml) roda manualmente pela aba **Actions** e chama o workflow reutilizável [`workflow-call.yaml`](.github/workflows/workflow-call.yaml).

## Chamada local

Use o caminho relativo `./.github/workflows/workflow-call.yaml` quando os dois workflows estão no mesmo repositório. O GitHub usa o mesmo commit para os dois arquivos. Essa forma só aceita o caminho, sem o sufixo `@ref`.

```yaml
jobs:
  chamar-workflow:
    uses: ./.github/workflows/workflow-call.yaml
```

## Chamada com caminho completo e versão

Use `dono/repositorio/.github/workflows/arquivo.yaml@ref` para selecionar a versão do workflow, no mesmo repositório ou em outro ao qual o chamador tenha acesso.

```yaml
jobs:
  chamar-workflow:
    uses: knz-365/workflow-call/.github/workflows/workflow-call.yaml@main
```

O valor depois de `@` pode ser uma branch (`@main`), uma tag existente (`@v1`, por exemplo) ou o SHA completo de um commit. A branch acompanha as atualizações, a tag referencia uma versão nomeada e o SHA fixa um commit específico. A referência escolhida precisa conter o arquivo com `on: workflow_call`.

## Inputs

O workflow chamado declara os parâmetros em `on.workflow_call.inputs` e lê os valores no contexto `inputs`. Cada parâmetro tem um tipo (`string`, `boolean` ou `number`) e pode ser obrigatório com `required: true`. O [`workflow-param.yaml`](.github/workflows/workflow-param.yaml) declara `param1` e `param2` como strings obrigatórias e lê os valores com `${{ inputs.param1 }}` e `${{ inputs.param2 }}`. No chamador, passe os valores em `with` no job que usa `uses`, como no `main.yaml`.

```yaml
jobs:
  workflow-param:
    uses: knz-365/workflow-call/.github/workflows/workflow-param.yaml@main
    with:
      param1: value1
      param2: value2
```

## Secrets

Para passar uma credencial, declare o nome que o workflow chamado espera em `on.workflow_call.secrets`. Neste exemplo, adicione `secrets` ao bloco `workflow_call` já existente em `workflow-param.yaml`, ao lado de `inputs`.

```yaml
on:
  workflow_call:
    secrets:
      api_token:
        required: true
```

No repositório chamador, cadastre `API_TOKEN` em **Settings → Secrets and variables → Actions**. No job que chama o workflow, adicione este bloco ao lado de `uses` e `with`.

```yaml
secrets:
  api_token: ${{ secrets.API_TOKEN }}
```

O workflow chamado acessa a credencial com `${{ secrets.api_token }}`. Para repassar todos os secrets disponíveis ao chamador, use `secrets: inherit` no lugar do mapeamento explícito. Essa opção funciona no mesmo repositório e entre repositórios da mesma organização ou empresa. [Documentação sobre inputs e secrets](https://docs.github.com/en/actions/how-tos/reuse-automations/reuse-workflows#using-inputs-and-secrets-in-a-reusable-workflow)

## `repository_dispatch`

`repository_dispatch` permite disparar workflows por um evento enviado pela API do GitHub. O workflow que recebe o evento precisa estar na branch padrão do repositório de destino. Use `types` para filtrar o `event_type` e leia os dados adicionais em `github.event.client_payload`. O exemplo abaixo recebe `executar-parametros` e encaminha os dois valores ao workflow reutilizável. [Documentação do evento](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#repository_dispatch)

```yaml
name: Executar parâmetros via API
on:
  repository_dispatch:
    types: [executar-parametros]

jobs:
  workflow-param:
    uses: ./.github/workflows/workflow-param.yaml
    with:
      param1: ${{ github.event.client_payload.param1 }}
      param2: ${{ github.event.client_payload.param2 }}
```

Depois de adicionar o workflow à branch padrão, envie o evento com `gh api`. Se usar um token de acesso pessoal com permissões granulares, conceda **Contents: Write** no repositório de destino. [Documentação da API](https://docs.github.com/en/rest/repos/repos#create-a-repository-dispatch-event)

```sh
gh api --method POST repos/knz-365/workflow-call/dispatches --input - <<'JSON'
{
  "event_type": "executar-parametros",
  "client_payload": {
    "param1": "value1",
    "param2": "value2"
  }
}
JSON
```

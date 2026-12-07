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

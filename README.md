# workflow-call

`workflow_call` é o evento do GitHub Actions que permite reutilizar um workflow em outros workflows. O arquivo reutilizável declara `on: workflow_call`, e o workflow chamador aponta para ele com `uses` dentro de um job. [Documentação do GitHub Actions](https://docs.github.com/en/actions/how-tos/reuse-automations/reuse-workflows)

O [`main.yaml`](.github/workflows/main.yaml) deste repositório usa `workflow_dispatch` para rodar manualmente pela aba **Actions** e imprime `Hello World`. Para reutilizá-lo, adicione `workflow_call` ao bloco `on` e, em outro workflow do mesmo repositório, declare o job abaixo.

```yaml
jobs:
  chamar-workflow:
    uses: ./.github/workflows/main.yaml
```

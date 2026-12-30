# FluentFlow.CourseImporter

Lê a pasta de um curso (vídeos, PDFs e zips de áudio), junta cada áudio à frase e à tradução e monta uma unidade
pronta para o módulo Cursos: uma pasta para enviar por FTP e um `course.json` que a API importa.

A pasta do curso **só é lida**. O que é gerado fica em `Output/`.

> `Input/`, `Output/` e `Cache/` têm conteúdo do curso e estão no `.gitignore`. Não os tires de lá.

## Passo a passo

```powershell
cd utils\FluentFlow.CourseImporter

dotnet run -- scan --unit 13      # o que há em cada aula e o que ficou de fora
dotnet run -- build --unit 13     # monta Output\ingles-intensivo\u13 e u13.json
dotnet run -- review --unit 13    # opcional: rever as frases duvidosas
dotnet run -- build --unit 13     # inclui as revisões (rápido: só refaz o que mudou)
dotnet run -- push --unit 13      # entrega à API
```

### push com FTP

1. Corre o `push` uma vez. Ele diz a pasta de destino, com o teu id de utilizador, e que os ficheiros estão em falta.
2. Envia a pasta `u13` por FTP, em modo binário, para esse destino.
3. Corre o `push` outra vez. A API confirma o tamanho e o hash de cada ficheiro e só grava se estiver tudo certo.

Repetir é seguro: actualiza a unidade e mantém o progresso e as correcções feitas na app.

### push para a API desta máquina

Com `ApiMediaRoot` preenchido, os ficheiros são copiados directamente, sem FTP:

```json
{ "Importer": { "ApiBaseUrl": "https://localhost:7001", "ApiMediaRoot": "../../src/FluentFlow.Api/App_Data/Courses" } }
```

Cria com isto um `importer.Development.json` (fora do git) e troca a porta pela da tua API. Para enviar para o servidor sem mexer
na configuração, usa `--api https://o-teu-servidor`; a cópia local só se faz quando o endereço é `localhost`.

### Login

O `push` pede o e-mail e a palavra-passe, que não são guardados. Se entras com Google ou Microsoft, define o token de acesso
da app numa variável de ambiente antes de correr: `$env:FLUENTFLOW_TOKEN = "…"`.

## Opções do build

| Opção | Efeito |
|---|---|
| `--with-lesson-audio` | Inclui o MP3 da aula. Fica de fora por omissão porque repete o som do vídeo. |
| `--no-transcribe` | Não usa o Whisper: as frases sem PDF ficam com o texto do nome do ficheiro. |
| `--no-translate` | Não envia frases para o MyMemory: ficam sem tradução, por rever. |

## Como decide

- **Vídeo**: se vier fragmentado (formato de streaming), refaz o índice com o ffmpeg, sem recomprimir. Sem isto o leitor não consegue
  avançar nem retomar a aula.
- **Frases com PDF**: o nome do áudio é o começo da frase, sem pontuação. O texto completo e a tradução vêm do PDF.
- **Frases sem PDF**: transcritas pelo Whisper, nesta máquina, e traduzidas pelo MyMemory, que é um serviço externo e recebe o texto
  da frase. Ficam sempre por rever.
- **Por rever**: também as que não têm tradução no PDF, as encontradas só por aproximação e as que têm um texto demasiado longo
  ou curto para a duração do áudio.
- **Ficheiros repetidos** na unidade são guardados uma vez.

O MyMemory tem uma quota diária, maior se preencheres `MyMemoryEmail`. Se acabar, o build termina na mesma; corre-o outra vez no dia
seguinte e ele traduz só o que falta.

## Configuração

- `importer.json`: caminhos, relativos a esta pasta. O ffmpeg e o modelo do Whisper são os da API.
- `Input/course-config.json`: unidades, títulos, tipos e dias das aulas. Modelo em `example-course-config.json`.
  `ignore`, no curso ou na aula, deixa ficheiros de fora (aceita `*`).
- `Input/corrections/u13.json`: as revisões. É trabalho manual, vale a pena ter cópia.

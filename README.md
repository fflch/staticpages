# static-pages

Páginas estáticas servidas por um container **nginx**. Cada subpasta da raiz (ex.: `virgilio/`) é um site independente, e o `index.html` da raiz lista essas subpastas automaticamente (consultando `/_sites/`, que o nginx devolve em JSON).

## Testando localmente com Docker

Pré-requisito: [Docker](https://docs.docker.com/get-docker/) instalado.

### 1. Construir a imagem

Na raiz do repositório:

```bash
docker build -t static-pages .
```

### 2. Subir o container

```bash
docker run --rm -d --name static-pages -p 8080:80 static-pages
```

Acesse no navegador: <http://localhost:8080>

- Página inicial (lista de sites): <http://localhost:8080/>
- Um site específico: <http://localhost:8080/virgilio/>
- JSON com a lista de subpastas: <http://localhost:8080/_sites/>

### 3. Parar o container

```bash
docker stop static-pages
```

(Como foi iniciado com `--rm`, o container é removido ao parar.)

### Reconstruir após alterações

Os arquivos são copiados para dentro da imagem no build, então depois de editar qualquer arquivo é preciso reconstruir e subir de novo:

```bash
docker stop static-pages
docker build -t static-pages .
docker run --rm -d --name static-pages -p 8080:80 static-pages
```

### Alternativa: editar sem reconstruir

Para ver as alterações na hora (sem rebuild), monte o diretório do repositório como volume:

```bash
docker run --rm -d --name static-pages -p 8080:80 \
  -v "$(pwd)":/usr/share/nginx/html:ro \
  -v "$(pwd)/.docker/nginx.conf":/etc/nginx/conf.d/default.conf:ro \
  nginx:1.27-alpine
```

Basta recarregar o navegador após editar os arquivos. Observação: nesse modo, arquivos como `README.md`, `Dockerfile` e a pasta `.docker/` ficam acessíveis pelo servidor, o que não acontece na imagem final (veja o `.dockerignore`).

### Usando a imagem publicada

A cada tag enviada ao GitHub, o workflow [.github/workflows/docker.yml](.github/workflows/docker.yml) publica a imagem no GitHub Container Registry. Para testar a versão publicada:

```bash
docker run --rm -p 8080:80 ghcr.io/fflch/static-pages:latest
```

### GitHub Pages

No mesmo workflow, depois que a imagem é publicada, o job `deploy-pages` extrai o conteúdo de `/usr/share/nginx/html` dessa imagem, gera um `_sites/index.html` estático (o mesmo JSON que o nginx devolve em `/_sites/`) e publica em <https://fflch.github.io/static-pages/>.

Configuração necessária (uma vez): em **Settings → Pages → Build and deployment → Source**, selecione **GitHub Actions**.

Como o site no Pages fica em um subcaminho (`/static-pages/`), use sempre caminhos **relativos** nos HTML (ex.: `_assets/...`, e não `/_assets/...`).

## Adicionando um novo site

1. Crie uma subpasta na raiz (ex.: `meusite/`) com um `index.html`.
2. Reconstrua a imagem e suba o container (passos acima).
3. A nova pasta aparece automaticamente na página inicial.

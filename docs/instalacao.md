# 📘 Documentação de Instalação — Ambiente Apache Airflow

Este guia descreve todo o processo necessário para preparar um ambiente local para executar o Apache Airflow utilizando **WSL**, **Docker**, **pyenv** e uma estrutura organizada de projeto.

---

# 🖥️ 1. Pré-requisitos

* Windows 10/11 com **WSL2** habilitado
* Distribuição Linux instalada (testado com **Ubuntu** e **Arch Linux**)
* Docker Desktop instalado
* Git instalado

> O Airflow **não roda nativamente no Windows**, portanto é obrigatório utilizar o **WSL**.

---

# 🐧 2. Instalação do WSL e escolha da distribuição

Recomenda-se utilizar **Ubuntu** pelo suporte e facilidade.

Instale o WSL e o Ubuntu:

```bash
wsl --install -d Ubuntu
```

Caso queira testar o Arch Linux:

```bash
wsl --install -d Arch
```

---

# 🐍 3. Instalação do pyenv no Ubuntu

Execute os comandos abaixo dentro do WSL:

## **3.1 Instalar dependências necessárias**

```bash
sudo apt update && sudo apt install -y \
    make build-essential libssl-dev zlib1g-dev \
    libbz2-dev libreadline-dev libsqlite3-dev wget curl llvm \
    libncursesw5-dev xz-utils tk-dev libxml2-dev \
    libxmlsec1-dev libffi-dev liblzma-dev
```

## **3.2 Instalar o pyenv**

```bash
curl https://pyenv.run | bash
```

## **3.3 Adicionar o pyenv ao shell**

Edite o `.bashrc`:

```bash
nano ~/.bashrc
```

Adicione ao final:

```bash
export PATH="$HOME/.pyenv/bin:$PATH"
eval "$(pyenv init -)"
eval "$(pyenv virtualenv-init -)"
```

Salve e recarregue:

```bash
source ~/.bashrc
```

---

# 🐍 4. Instalar Python 3.12.0 com o pyenv

```bash
pyenv install 3.12.0
```

Definir como versão global:

```bash
pyenv global 3.12.0
```

Verificar:

```bash
python --version
```

> Deve aparecer `Python 3.12.0`

---

# 📁 5. Estrutura de diretórios do projeto Airflow

Certifique-se de que seu projeto contém os seguintes arquivos **na raiz**:

```
.
├── Dockerfile
├── docker-compose.yaml
├── Makefile
├── requirements.txt
├── .env
├── config/
├── conf/        # chaves e configs sensíveis
├── dags/
├── data/
```

Descrição:

* **Dockerfile** → imagem customizada do Airflow
* **docker-compose.yaml** → sobe a stack completa
* **Makefile** → automação dos comandos
* **requirements.txt** → dependências Python para DAGs
* **conf/** → chaves de APIs e arquivos sensíveis
* **config/** → configurações gerais
* **dags/** → suas DAGs
* **data/** → arquivos utilizados nos pipelines
* **.env** → variáveis de ambiente do Airflow

---

# 🔐 6. Criar o arquivo `.env`

Na raiz do projeto, crie o arquivo:

```bash
nano .env
```

Cole dentro:

```env
AIRFLOW_UID=1001
AIRFLOW_IMAGE_NAME=escolamobile/apache-airflow:latest
_AIRFLOW_WWW_USER_USERNAME=airflow
_AIRFLOW_WWW_USER_PASSWORD=ESDGFBV32454DSFDF3
```

Salve e feche.

---

# ⚙️ 7. Inicializar o ambiente do Airflow

Execute:

```bash
make airflow-init
```

O comando irá:

* criar uma **venv**
* instalar dependências internas
* preparar diretórios de logs e estado

---

# 🐍 8. Ativar a venv e instalar dependências adicionais

Ative o ambiente virtual criado:

```bash
source venv/bin/activate
```

Instale os requisitos do projeto:

```bash
pip install -r requirements.txt
```

---

# 🏗️ 9. Build e inicialização dos containers

Com tudo pronto, execute:

```bash
make build
```

Depois:

```bash
make up
```

Isso irá:

* construir as imagens Docker
* subir toda a stack Airflow
* disponibilizar a interface web em
  **[http://localhost:8080](http://localhost:8080)**

---

# 🎉 10. Acessar o Airflow

Abra o navegador:

```
http://localhost:8080
```

Login padrão definido no `.env`:

* **Usuário:** `airflow`
* **Senha:** a definida no arquivo `.env`
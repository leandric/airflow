# 📘 Documentação — Como Criar uma DAG no Apache Airflow

Este guia descreve **como criar uma DAG padrão ETL (Extração → Transformação → Carga)** utilizando a estrutura adotada no projeto, seguindo boas práticas, organização e utilização de variáveis pela interface do Airflow.

Todas as DAGs devem ser criadas no diretório:

```
/dags
```

Recomenda-se utilizar como referência o arquivo:

```
DAG_exemplo_mysql.py
```

---

# 🧩 Estrutura Geral de uma DAG

Uma DAG no Airflow é composta por **5 partes principais**:

1. Importações
2. Definição das variáveis
3. Funções das Tasks
4. Definição da DAG
5. Definição do fluxo de execução (dependências)

Abaixo, cada etapa está documentada em detalhes.

---

# 1️⃣ Importações

A primeira parte da DAG contém **todas as importações essenciais**, incluindo módulos do Airflow, bibliotecas auxiliares e funções dos scripts internos de extração, transformação e carga.

Exemplo recomendado:

```python
from airflow import DAG
from airflow.sdk import Variable
from airflow.utils.trigger_rule import TriggerRule
from airflow.operators.python import PythonOperator
from datetime import datetime, timedelta

from scripts.extract.extract import extract_data
from scripts.transform.avaliacoes_fund_integral import transform 
from scripts.load.load import load_to_target
from scripts.utils.clean_temp import delete_file_if_exists
import os
```

Observações:

* Cada DAG deve importar somente o que realmente usa.
* Scripts internos ficam em `dags/scripts/` e devem ser importados indicando o caminho correto.

---

# 2️⃣ Definição das Variáveis

Nesta etapa, carregamos variáveis configuradas pela **interface do Airflow**, dentro de *Admin → Variables*.

O padrão adotado é:

* Nome da variável JSON = **nome do arquivo da DAG**
* Conteúdo = JSON com todas as configs da DAG

Exemplo de leitura das variáveis:

```python
n = os.path.basename(__file__)
DAG_CONF = Variable.get(n, deserialize_json=True)

CONN = DAG_CONF['CONN']
TABELA_DESTINO = DAG_CONF['TABELA_DESTINO']
DAG_ID = DAG_CONF['DAG_ID']
RETRIES = DAG_CONF['retries']
RETRY_DELAY = DAG_CONF['retry_delay']
SCHEDULE_INTERVAL = DAG_CONF['schedule_interval']
DESCRIPTION = DAG_CONF['DESCRICAO']
TAGS = DAG_CONF['TAGS']
```

## 📌 Padrão do JSON utilizado

```json
{
  "DAG_exemplo_mysql.py": {
    "CONN": "MOBILE_BI_PROD",
    "DAG_ID": "DAG_EXEMPLO_MYSQL",
    "DESCRICAO": "DAG_DE_EXEMPLO_MYSQL",
    "TABELA_DESTINO": "TABELA_EXEMPLO",
    "TAGS": [
      "RELATORIO DE EXEMPLO",
      "DEV"
    ],
    "retries": 0,
    "retry_delay": 120,
    "schedule_interval": "15 5 * * 1-5"
  }
}
```

### 🔎 Importante

* `retries` → número de tentativas caso uma task falhe
* `retry_delay` → intervalo entre tentativas (em segundos)

---

# 3️⃣ Funções das Tasks

Cada DAG deve possuir normalmente **3 tasks principais**:

1. **extração**
2. **transformação**
3. **upload para BigQuery**
4. (Opcional) limpeza de arquivos temporários

Abaixo está o modelo padrão utilizado.

---

## 🟦 Task 1 — Extração

Define a **query** e chama a função `extract_data`.

```python
def extracao(**kwargs):
    confs = Variable.get(CONN, deserialize_json=True)
    query = """
    SELECT * FROM GRADE_SERIE
    """
    path_file = extract_data(**confs, query=query)
    return path_file
```

---

## 🟩 Task 2 — Transformação

Utiliza o arquivo físico gerado pela extração e chama a função `transform` localizada em:

```
dags/scripts/transform/exemplo_mysql.py
```

```python
def transformacao(**kwargs):
    ti = kwargs['ti']
    path_file = ti.xcom_pull(task_ids='task_extract', key='return_value')
    path_file = transform(path_file)
    return path_file
```

---

## 🟥 Task 3 — Carga no BigQuery

Toma o path do arquivo transformado e utiliza a função `load_to_target`.

```python
def upload_to_bigquery(**kwargs):
    TABELA = TABELA_DESTINO
    
    ti = kwargs['ti']
    path_file = ti.xcom_pull(task_ids='task_transform', key='return_value')
    confs = Variable.get("DESTINO", deserialize_json=True)
    load_to_target(**confs, name_table=TABELA, path_file=path_file)

    return path_file
```

---

## 🧹 Task 4 — Limpeza (opcional)

Usa funções utilitárias para remover arquivos temporários.

```python
def clean_temp_files(**kwargs):
    delete_file_if_exists()
```

---

# 4️⃣ Definição da DAG

Nesta etapa definimos:

* ID da DAG
* Schedule
* Timeout
* Tags
* Tasks associadas às funções criadas

Exemplo:

```python
with DAG(
    dag_id=DAG_ID,
    start_date=datetime(2025, 6, 1),
    schedule=SCHEDULE_INTERVAL,
    catchup=False,
    description=DESCRIPTION,
    dagrun_timeout=timedelta(minutes=Variable.get('TASK_TIMEOUT', deserialize_json=True)),
    tags=TAGS,
) as dag:

    task_extract = PythonOperator(
        task_id='task_extract',
        python_callable=extracao,
        retries=RETRIES,
        retry_delay=RETRY_DELAY)

    task_transform = PythonOperator(
        task_id='task_transform',
        python_callable=transformacao)

    task_load = PythonOperator(
        task_id='task_load',
        python_callable=upload_to_bigquery)
    
    task_clean = PythonOperator(
        task_id='task_clean',
        python_callable=clean_temp_files)
```

---

# 5️⃣ Definição do Fluxo da DAG (Dependências)

Por fim, definimos como as tasks se conectam.

## ▶️ Sequência linear (padrão ETL)

```python
task_extract >> task_transform >> task_load >> task_clean
```

## ▶️ Dependências sequenciais

```
task1 >> task2 >> task3
```

## ▶️ Execução paralela

```
[task1, task2] >> task3
```

## ▶️ Paralelo e sequencial misturado

```
[task1, task2] >> task3
task_alone
```

Para mais padrões, consulte a documentação oficial do Airflow ou utilize ferramentas de IA.
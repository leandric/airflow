Aqui está uma documentação em **Markdown**, clara e organizada, seguindo exatamente o que você pediu:

---

# 📘 Documentação — Arquitetura Airflow em Produção
### Versão do airflow utilizada 3.0.2

## 🌀 O que é o Apache Airflow?

O **Apache Airflow** é uma plataforma open-source para **orquestração de fluxos de trabalho (workflows)**. Ele permite criar, agendar e monitorar pipelines de dados de maneira escalável e confiável.
Sua principal característica é permitir que processos complexos sejam organizados como **DAGs (Directed Acyclic Graphs)**, com dependências explícitas e controle detalhado de execução.

---

## 🎯 Por que utilizamos o Airflow?

Utilizamos o Airflow devido à necessidade de **subir dados tratados para o BigQuery**, garantindo que estejam disponíveis para consumo no **Looker**.
A solução atendeu perfeitamente ao cenário porque:

* Permite **criar e executar scripts personalizados de ETL** usando Python, Shell, SQL, APIs etc.
* Oferece uma **interface visual robusta**, onde é possível acompanhar a execução de cada etapa.
* Possui um sistema de **logs extremamente completo**, o que **não seria possível** apenas com scripts rodando em servidores sem um esforço grande de desenvolvimento.
* É fácil de **escalar**, adicionar workers, gerenciar paralelismo e monitorar o sistema como um todo.
---
# Documentação Móbile

* [Configuração do embiente de Desenvolviemto](/docs/instalacao.md)
* [Como criar uma DAG](/docs/criacao_de_dag.md)

---
## 🏗️ Estrutura em Produção

Atualmente, em produção, utilizamos o Airflow em uma stack gerenciada pelo **Portainer**, composta pelos seguintes containers:

---

# 🧱 Containers da Stack e Suas Funções

## **1. apiserver**

O **API Server** expõe a API REST do Airflow.
Ele permite que serviços externos ou interfaces do próprio Airflow comuniquem-se com o sistema, realizando ações como:

[LINK da interface WEB](https://dev.escolamobile.com.br/apache-airflow/)

* listar DAGs,
* disparar execuções,
* consultar status,
* manipular conexões ou variáveis (dependendo da configuração).

É o ponto central de comunicação programática da plataforma.

---

## **2. dag-processor**

É o componente responsável por **parsear, analisar e interpretar os DAGs**.
Ele:

* lê os arquivos Python na pasta `dags/`,
* valida sintaxe,
* identifica tasks e dependências,
* converte o DAG para o formato utilizado pelos demais componentes do Airflow.

Sem o `dag-processor`, nenhum DAG entra na interface para ser executado.

---

## **3. scheduler**

O **Scheduler** é o coração do Airflow. Ele:

* verifica periodicamente quais tasks precisam ser executadas,
* envia tarefas para a fila do executor (que pode ser via Celery, Kubernetes, Local, etc.),
* aplica regras de dependência, prioridades e SLAs.

É o responsável por garantir que tudo ocorra no tempo certo.

---

## **4. trigger**

O **Triggerer** executa **triggers assíncronos**, usados principalmente por operadores async (como sensores assíncronos).
Ele é projetado para operações que ficam "aguardando algo acontecer", mas **sem bloquear workers**, como:

* esperar um arquivo chegar num bucket,
* aguardar resposta de uma API,
* monitorar uma partição do BigQuery.

É fundamental para otimizar o uso dos workers.

---

## **5. worker (2 containers — 12GB RAM / 3 CPUs cada)**

Os **Workers** são responsáveis por **executar efetivamente as tasks** configuradas nas DAGs.

Eles:

* processam transformações de dados,
* realizam consultas no BigQuery,
* executam scripts Python, SQL ou Bash,
* podem rodar múltiplas tasks em paralelo.

Como usamos dois workers relativamente grandes (12GB RAM / 3 CPUs), temos capacidade para pipelines mais pesados e paralelos.

---

## **6. postgres**

O **PostgreSQL** é o **banco de dados backend** do Airflow.
Ele armazena:

* metadados das DAGs,
* histórico de execuções,
* logs,
* variáveis,
* conexões,
* status de tasks.

Sem o banco, o Airflow não teria memória do que fez ou deveria fazer.

---

## **7. redis**

O **Redis** é utilizado como **message broker** para o Celery Executor.
Ele é responsável por:

* manter a fila de tarefas enviadas pelo scheduler,
* distribuir essas tarefas para os workers,
* controlar estados temporários de execução.

É essencial para garantir que o Airflow execute várias tasks em paralelo de forma coordenada.

---


from datetime import datetime, timedelta
from airflow import DAG
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from airflow.operators.bash import BashOperator

default_args = {
    "owner": "data-engineering",
    "depends_on_past": False,
    "retries": 2,
    "retry_delay": timedelta(minutes=2),
}

with DAG(
    dag_id="pharma_snowflake_snowpark_dbt_pipeline",
    default_args=default_args,
    description="Orchestrates Snowflake Stream/Snowpark Silver merge and dbt Gold Mart build",
    schedule="0 * * * *",
    start_date=datetime(2026, 12, 1),
    catchup=False,
    max_active_runs=1,
    tags=["snowflake", "snowpark", "dbt", "pharma"],
) as dag:

    run_snowpark_silver_merge = SnowflakeOperator(
        task_id="run_snowpark_silver_merge",
        snowflake_conn_id="snowflake_pharma_conn",
        sql="CALL pharma_dw.silver.sp_process_claims_snowpark();",
    )

    check_dbt_source_freshness = BashOperator(
        task_id="check_dbt_source_freshness",
        bash_command="cd /opt/airflow/dags/pharma_dbt && dbt source freshness --profiles-dir .",
    )

    run_dbt_build = BashOperator(
        task_id="run_dbt_build",
        bash_command="cd /opt/airflow/dags/pharma_dbt && dbt build --profiles-dir .",
    )

    run_snowpark_silver_merge >> check_dbt_source_freshness >> run_dbt_build

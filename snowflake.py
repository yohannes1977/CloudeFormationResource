# read data from s3 and load into snowflake table using python


import snowflake.connector
import os
from snowflake.connector import DictCursor
from dotenv import load_dotenv
load_dotenv()
import logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)
def load_data_to_snowflake():
    try:
        # Connect to Snowflake
        ctx = snowflake.connector.connect(
            user=os.getenv('SNOWFLAKE_USER'),
            password=os.getenv('SNOWFLAKE_PASSWORD'),
            account=os.getenv('SNOWFLAKE_ACCOUNT'),
            warehouse=os.getenv('SNOWFLAKE_WAREHOUSE'),
            database=os.getenv('SNOWFLAKE_DATABASE'),
            schema=os.getenv('SNOWFLAKE_SCHEMA')
        )
        cs = ctx.cursor(DictCursor)
        try:
            # Create a stage for S3 bucket
            cs.execute("""
                CREATE OR REPLACE STAGE my_s3_stage
                URL='s3://my-bucket/path/'
                CREDENTIALS=(AWS_KEY_ID='{}' AWS_SECRET_KEY='{}')
                FILE_FORMAT=(TYPE=CSV FIELD_DELIMITER=',' SKIP_HEADER=1);
            """.format(os.getenv('AWS_KEY_ID'), os.getenv('AWS_SECRET_KEY')))
            logger.info("Stage created successfully.")

            # Load data from S3 to Snowflake table
            cs.execute("""
                COPY INTO my_table
                FROM @my_s3_stage
                FILES = ('datafile1.csv', 'datafile2.csv')
                ON_ERROR = 'CONTINUE';
            """)
            logger.info("Data loaded successfully into Snowflake table.")
        finally:
            cs.close()
    except Exception as e:
        logger.error(f"An error occurred: {e}")
    finally:
        ctx.close()
/* generate snow pipe for loading data from S3 to Snowflake */
CREATE OR REPLACE PIPE my_snowpipe AS
COPY INTO my_table
FROM @my_s3_stage
FILE_FORMAT = (TYPE = 'CSV' FIELD_OPTIONALLY_ENCLOSED_BY = '"' SKIP_HEADER = 1)
ON_ERROR = 'CONTINUE';
/* end of snowpipe.sql */

/* To start the pipe, use the following command */
-- ALTER PIPE my_snowpipe REFRESH;
/* end of snowpipe.sql */
/* end of sno 


#create steam table for real time data ingestion */wpipe.sql */
CREATE OR REPLACE STREAM my_stream ON TABLE my_table
APPEND_ONLY = TRUE;
/* end of snowpipe.sql */wpipe.sql */
#write a query to select data from the stream */ and insert into another table */
INSERT INTO another_table (column1, column2, column3)
SELECT column1, column2, column3

#craete a task to automate the data loading process */
CREATE OR REPLACE TASK my_task
WAREHOUSE = my_warehouse
SCHEDULE = 'USING CRON 0 * * * * UTC'
AS
INSERT INTO another_table (column1, column2, column3)
SELECT column1, column2, column3
FROM my_stream;wpipe.sql */m real time data ingestion */
import sys
from awsglue.context import GlueContext
from awsglue.job import Job
from awsglue.utils import getResolvedOptions
from pyspark.context import SparkContext
from pyspark.sql import functions as F

args = getResolvedOptions(sys.argv, ["JOB_NAME"])
sc = SparkContext()
glueContext = GlueContext(sc)
spark = glueContext.spark_session
job = Job(glueContext)
job.init(args["JOB_NAME"], args)

# Paths for Medallion layers
BRONZE_PATH = "s3://gitpulse-777910569870-aps1/bronze/github_events/"
SILVER_PATH = "s3://gitpulse-777910569870-aps1/warehouse/silver/github_events/"

# 1. Read raw JSON from Bronze layer
raw_df = spark.read.option("multiLine", "true").json(BRONZE_PATH)

# 2. Flatten nested JSON fields & cast types
silver_df = raw_df.select(
    F.col("id").alias("event_id"),
    F.col("type").alias("event_type"),
    F.col("actor.login").alias("actor_login"),
    F.col("repo.name").alias("repo_name"),
    F.col("public").cast("boolean").alias("is_public"),
    F.to_timestamp(F.col("created_at")).alias("event_ts"),
).withColumn("dt", F.to_date(F.col("event_ts")))

# 3. Deduplicate by unique event_id
dedup_df = silver_df.dropDuplicates(["event_id"])

# 4. Write partitioned Snappy Parquet to Silver layer
(
    dedup_df.write.mode("overwrite")
    .partitionBy("dt")
    .option("compression", "snappy")
    .parquet(SILVER_PATH)
)

job.commit()

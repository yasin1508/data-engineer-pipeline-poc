FROM apache/spark:3.5.3-scala2.12-java17-python3-ubuntu

USER root

ENV ICEBERG_VERSION=1.6.1
ENV AWS_SDK_VERSION=2.29.45

# Iceberg Spark runtime + AWS bundle for S3FileIO
RUN curl -fsSL -o /opt/spark/jars/iceberg-spark-runtime.jar \
    "https://repo1.maven.org/maven2/org/apache/iceberg/iceberg-spark-runtime-3.5_2.12/${ICEBERG_VERSION}/iceberg-spark-runtime-3.5_2.12-${ICEBERG_VERSION}.jar" && \
    curl -fsSL -o /opt/spark/jars/iceberg-aws-bundle.jar \
    "https://repo1.maven.org/maven2/org/apache/iceberg/iceberg-aws-bundle/${ICEBERG_VERSION}/iceberg-aws-bundle-${ICEBERG_VERSION}.jar"

# Copy any additional local JARs (e.g. horizon-specific overrides)
COPY jars/ /opt/spark/jars-extra/
RUN if ls /opt/spark/jars-extra/*.jar 1>/dev/null 2>&1; then \
      cp /opt/spark/jars-extra/*.jar /opt/spark/jars/; \
    fi

COPY entrypoint.sh /opt/entrypoint.sh
RUN chmod +x /opt/entrypoint.sh

ENV SPARK_HOME=/opt/spark
ENV PATH="${SPARK_HOME}/bin:${PATH}"

WORKDIR /opt/spark/work-dir

ENTRYPOINT ["/opt/entrypoint.sh"]
CMD ["spark-sql"]

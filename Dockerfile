# Базовый образ Ubuntu 22.04
FROM ubuntu:22.04

# Переменные окружения
ENV HADOOP_VER=3.3.6
ENV SPARK_VER=3.5.1
ENV SPARK_DIR=/opt/spark
ENV HADOOP_DIR=/opt/hadoop
ENV JAVA_HOME=/usr/lib/jvm/java-11-openjdk
ENV PATH=$PATH:$HADOOP_DIR/bin:$HADOOP_DIR/sbin:$SPARK_DIR/bin:$SPARK_DIR/sbin
ENV PYSPARK_PYTHON=python3
ENV PYSPARK_DRIVER_PYTHON=python3

# Системные пакеты
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y \
    wget curl ssh openssh-server openjdk-11-jdk \
    python3 python3-pip python3-venv git nano vim \
    net-tools iputils-ping \
    && rm -rf /var/lib/apt/lists/*

# Пользователь для сервисов
RUN useradd -m -s /bin/bash sparkuser && \
    echo "sparkuser:sparkuser" | chpasswd

# Hadoop
RUN wget -q https://archive.apache.org/dist/hadoop/common/hadoop-${HADOOP_VER}/hadoop-${HADOOP_VER}.tar.gz \
    && tar -xzf hadoop-${HADOOP_VER}.tar.gz -C /opt \
    && mv /opt/hadoop-${HADOOP_VER} ${HADOOP_DIR} \
    && rm hadoop-${HADOOP_VER}.tar.gz

# Spark
RUN wget -q https://archive.apache.org/dist/spark/spark-${SPARK_VER}/spark-${SPARK_VER}-bin-hadoop3.tgz \
    && tar -xzf spark-${SPARK_VER}-bin-hadoop3.tgz -C /opt \
    && mv /opt/spark-${SPARK_VER}-bin-hadoop3 ${SPARK_DIR} \
    && rm spark-${SPARK_VER}-bin-hadoop3.tgz

# Python-библиотеки
RUN pip3 install --no-cache-dir \
    jupyter==1.0.0 pyspark==3.5.1 pandas==2.3.0 \
    matplotlib==3.10.3 seaborn==0.13.2 scikit-learn==1.3.0 numpy==1.24.3

# SSH-ключи
RUN ssh-keygen -t rsa -P '' -f /root/.ssh/id_rsa \
    && cat /root/.ssh/id_rsa.pub >> /root/.ssh/authorized_keys \
    && chmod 0600 /root/.ssh/authorized_keys

# Конфигурация Hadoop
COPY config/ /tmp/config/

RUN mkdir -p ${HADOOP_DIR}/etc/hadoop \
    && cp /tmp/config/core-site.xml ${HADOOP_DIR}/etc/hadoop/ \
    && cp /tmp/config/hdfs-site.xml ${HADOOP_DIR}/etc/hadoop/ \
    && cp /tmp/config/mapred-site.xml ${HADOOP_DIR}/etc/hadoop/ \
    && cp /tmp/config/yarn-site.xml ${HADOOP_DIR}/etc/hadoop/ \
    && cp /tmp/config/hadoop-env.sh ${HADOOP_DIR}/etc/hadoop/

# Конфигурация Spark
RUN cp /tmp/config/spark-env.sh ${SPARK_DIR}/conf/

# Директории
RUN mkdir -p /tmp/hdfs_data/name /tmp/hdfs_data/data \
    /var/log/hadoop /var/log/spark /app/data

# Права доступа
RUN chown -R sparkuser:sparkuser /opt/hadoop /opt/spark \
    /tmp/hdfs_data /var/log/hadoop /var/log/spark /app

# Скрипты
COPY scripts/start-services.sh /usr/local/bin/
COPY scripts/download-dataset.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/start-services.sh /usr/local/bin/download-dataset.sh

# Проект
COPY . /app/
RUN chown -R sparkuser:sparkuser /app

WORKDIR /app

EXPOSE 8888 4040 8080 8088 9870 9000 9864

CMD ["/usr/local/bin/start-services.sh"]
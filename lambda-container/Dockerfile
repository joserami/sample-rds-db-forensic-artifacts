FROM public.ecr.aws/lambda/python:3.12

# Apply the latest Amazon Linux 2023 security updates. The base image can lag behind them, and its dnf is locked to
# the image's own release, so a plain "dnf upgrade" finds nothing.
RUN dnf -y --releasever=latest upgrade \
    && dnf clean all

# Install system dependencies for database drivers
RUN dnf install -y \
    unixODBC-devel \
    postgresql-devel \
    openssl-devel \
    pam-devel \
    && dnf clean all

# Copy requirements and install Python packages
COPY requirements.txt ${LAMBDA_TASK_ROOT}/
RUN pip install --no-cache-dir -r ${LAMBDA_TASK_ROOT}/requirements.txt

# Copy Lambda function code
COPY main.py ${LAMBDA_TASK_ROOT}/
COPY worker.py ${LAMBDA_TASK_ROOT}/
COPY db_connector.py ${LAMBDA_TASK_ROOT}/

CMD ["main.handler"]

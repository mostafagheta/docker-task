FROM jenkins/jenkins:lts

USER root

# -------------------------------
# Base dependencies
# -------------------------------
RUN apt-get update && apt-get install -y \
    apt-transport-https \
    ca-certificates \
    curl \
    gnupg \
    lsb-release \
    unzip \
    && rm -rf /var/lib/apt/lists/*

# -------------------------------
# Docker CLI
# -------------------------------
RUN curl -fsSL https://download.docker.com/linux/debian/gpg | gpg --dearmor \
    -o /usr/share/keyrings/docker-archive-keyring.gpg && \
    echo "deb [arch=amd64 signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] \
    https://download.docker.com/linux/debian $(lsb_release -cs) stable" \
    > /etc/apt/sources.list.d/docker.list && \
    apt-get update && \
    apt-get install -y docker-ce-cli && \
    rm -rf /var/lib/apt/lists/*

# -------------------------------
# kubectl
# -------------------------------
RUN curl -fsSL https://dl.k8s.io/release/$(curl -fsSL https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl \
    -o /usr/local/bin/kubectl && \
    chmod +x /usr/local/bin/kubectl

# -------------------------------
# AWS CLI v2
# -------------------------------
RUN curl -fsSL https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip \
    -o awscliv2.zip && \
    unzip awscliv2.zip && \
    ./aws/install && \
    rm -rf aws awscliv2.zip

# -------------------------------
# Docker group access
# -------------------------------
RUN groupadd -g 999 docker || true && usermod -aG docker jenkins

# -------------------------------
# Jenkins plugins
# -------------------------------
COPY plugins.txt /usr/share/jenkins/ref/plugins.txt
RUN jenkins-plugin-cli --plugin-file /usr/share/jenkins/ref/plugins.txt

USER jenkins
# docker build -t mostafagheta/jenkins:latest .
#---------------------------------------
#docker run -d \
#  -p 8081:8080 \
#  -v /var/run/docker.sock:/var/run/docker.sock \
#  -v /home/mostafagheta/jenkins_volume:/var/lib/jenkins \
#  --name jenkins \
#  mostafagheta/jenkins:latest
#---------------------------------------
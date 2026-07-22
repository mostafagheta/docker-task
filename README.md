# Jenkins Behind Nginx Reverse Proxy

This project uses **Docker Compose** to run two containers:

- **Nginx** – acts as a reverse proxy 
What "reverse proxy" means here

Instead of users hitting Jenkins directly, all traffic goes to Nginx first, and Nginx forwards ("proxies") those requests to Jenkins behind the scenes. This is a common real-world pattern because it lets you:

Control access/security at a single entry point
Add SSL/TLS termination, caching, or load balancing later
Hide the internal port/service structure from end users

- **Jenkins** – acts as the Continuous Integration (CI) server

## How It Works

The Nginx configuration contains the following directive:

```nginx
proxy_pass http://jenkins-test:8080;
```

The hostname `jenkins-test` is the **service name** defined in `docker-compose.yml`.

Since both containers are connected to the same Docker network (`jenkins-net`), Docker provides an internal DNS service that allows Nginx to communicate with Jenkins using its service name instead of an IP address.

### Request Flow

```
Browser
   │
   ▼
localhost:80
   │
   ▼
Nginx
   │
proxy_pass
   │
   ▼
jenkins:8080
```

Users access **Nginx** on port **80**, while Nginx forwards all HTTP requests internally to **Jenkins**, which listens on its default port **8080**.

This setup hides Jenkins from direct access and provides a single entry point for incoming requests.

## Persistent Storage

A named volume called **jenkins_home** is used to store Jenkins data:

- Jobs
- Plugins
- Users
- Credentials
- Configuration

Because the data is stored in a Docker volume, it persists even if the Jenkins container is removed or recreated.

## Running the Application

Start both containers in detached mode:

```bash
docker compose up -d
```

After the containers start successfully, open your browser and visit:

```
http://localhost
```

Nginx will automatically forward the request to Jenkins running internally on port **8080**, and you should see the Jenkins setup wizard.

## Initial Jenkins Administrator Password

On the first startup, Jenkins generates a one-time administrator password.

Retrieve it by running:

```bash
docker exec jenkins-test cat /var/jenkins_home/secrets/initialAdminPassword
```

Copy the displayed password and paste it into the Jenkins setup page to complete the initial configuration.

# Assignment 2: Dockerize a Flask Application with Basic CI

## Project Overview

The objective of this assignment is to demonstrate Docker containerization and understand how Continuous Integration (CI) automates application build and testing.

A simple Flask application is containerized using Docker, and GitHub Actions is configured to automatically build the Docker image and test the application's health endpoint on every push to the `main` branch.

## Tech Stack

- Python 3.12
- Flask
- Docker
- Git and GitHub
- GitHub Actions
- Linux / WSL

## Project Structure

```text
docker-flask-app/
├── app.py
├── requirements.txt
├── Dockerfile
├── .dockerignore
├── README.md
├── screenshots/
│   ├── docker-build.png
│   ├── health-check.png
│   └── github-actions.png
└── .github/
    └── workflows/
        └── build.yml
```

---

## Task 1: Create a Repository with the Provided Flask Application

Created a GitHub repository containing the provided Flask application and its dependencies.

The application provides two endpoints:

- `/` - Returns a welcome message.
- `/health` - Returns the health status of the application.

The Flask application listens on `0.0.0.0` and port `5000` so that it can be accessed from outside the Docker container.

**Dependency:** `requirements.txt` contains Flask.

**GitHub Repository:**  
https://github.com/Nishu-kumari-14/docker-flask-app

---

## Task 2: Write a Dockerfile, Build the Image, Run the Container, and Test the Application

Created a Dockerfile to containerize the Flask application.

### Docker Configuration

The Dockerfile:
- Uses `python:3.12-slim` as the base image.
- Sets `/app` as the working directory.
- Installs dependencies from `requirements.txt`.
- Creates a non-root user named `appuser`.
- Runs the application as `appuser`.
- Exposes port `5000`.

### Build Docker Image

```bash
docker build -t myapp .
```

### Run Docker Container

```bash
docker run -d -p 5000:5000 --name flask-container myapp
```

### Verify Running Container

```bash
docker ps
```

### Test the Health Endpoint

```bash
curl localhost:5000/health
```

**Expected Output:**

```json
{"status":"ok"}
```

### Screenshot Evidence

The following screenshots demonstrate successful Docker image building and application testing.

**1. Docker Image Build**

![Docker Build](screenshots/docker-build.png)

**2. Application Health Check**

![Health Check](screenshots/health-check.png)

The screenshot shows the `curl localhost:5000/health` command and its response.

### Stop and Remove Container

```bash
docker stop flask-container
docker rm flask-container
```

---

## Task 3: Add a GitHub Actions Workflow to Build the Docker Image on Every Push

Configured a GitHub Actions workflow at:

`.github/workflows/build.yml`

The workflow automatically triggers whenever code is pushed to the `main` branch.

### CI Workflow Steps

1. **Checkout repository:** Retrieves the latest source code.
2. **Build Docker image:** Builds the Docker image on a GitHub-hosted Ubuntu runner.
3. **Run container:** Starts the Flask application inside a Docker container.
4. **Health check:** Uses `curl` to test the `/health` endpoint.
5. **Stop container:** Stops the container after testing, even if an earlier step fails.

The health-check step retries the request if the application needs additional startup time. If the endpoint does not respond successfully within the retry period, the workflow fails.

### CI Verification

The GitHub Actions workflow completed successfully.

- Docker image built successfully.
- Container started successfully.
- Health endpoint returned `{"status":"ok"}`.
- Container stopped after testing.

No Docker registry push is performed, as it is not required by the assignment.

### GitHub Actions Screenshot

![GitHub Actions](screenshots/github-actions.png)

---

## Task 4: Identify and Fix the Bugs in the Teammate's Dockerfile

The teammate provided the following Dockerfile:

```dockerfile
FORM python:3.12-slim
WORKDIR /app
COPY . .
RUN pip install -r requirement.txt
CMD ["python", "app.py"]
```

The following problems were identified and fixed:

| Original Problem | Explanation | Fix |
|---|---|---|
| `FORM` instead of `FROM` | Invalid Docker instruction. | Changed `FORM` to `FROM`. |
| `requirement.txt` | Incorrect dependency filename. | Changed it to `requirements.txt`. |
| `COPY . .` | Copies the entire build context. | Used specific COPY instructions for required files. |
| Missing `EXPOSE` | Application port was not documented. | Added `EXPOSE 5000`. |
| Missing non-root user | Application would run as root by default. | Created and configured `appuser`. |

### Incorrect Docker Run Command

Original command:

```bash
docker run -p 5000:8080 myapp
```

**Problem:** The Flask application listens on port `5000` inside the container, but the command maps host port `5000` to container port `8080`.

**Fix:**

```bash
docker run -p 5000:5000 myapp
```

### Additional Application Issue

The Flask application must listen on `0.0.0.0` rather than only `127.0.0.1`, so it can receive requests through the Docker container's published port.

The supplied Python code also required proper indentation inside the function bodies.

---

## Bonus Tasks Implemented

The following optional improvements were also implemented:

1. **`.dockerignore`:** Excludes unnecessary files such as `.git`, virtual environments, Python cache files, and `.env` from the Docker build context.
2. **Non-root user:** Runs the Flask application as `appuser` instead of root, improving container security.
3. **Automated health check:** GitHub Actions starts the container and tests the `/health` endpoint using `curl`.
4. **Container cleanup:** Stops the container after testing.

## Conclusion

This assignment demonstrates practical understanding of Docker containerization, Docker image building, container execution, port mapping, bug identification, and CI automation using GitHub Actions.

The automated workflow verifies that the Docker image builds successfully and that the Flask application runs and responds correctly inside the container.


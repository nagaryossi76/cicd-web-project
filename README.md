# CI/CD Web Project - Task Manager



A two-tier Task Manager web application built with **Python (Flask)** and **MySQL**, containerized with **Docker**, and automated with a **Jenkins** CI/CD pipeline.



## Architecture & Tech Stack

- **Backend / Web:** Python 3, Flask (`flask==3.0.3`), `mysql-connector-python==9.1.0`

- **Database:** MySQL 8.4 (`tasks_db` database, `tasks` table)

- **Containerization:** Docker (dedicated bridge network `cicd-web-project_default` and persistent volume `cicd-web-project_db_data`)

- **CI/CD:** Jenkins Declarative Pipeline (`Jenkinsfile`) with automatic SCM polling (`pollSCM`)

- **Version Control:** Git & GitHub (`main` branch)

## Project Structure
- `app.py`-  Flask web application exposing routes `/`, `/add`, `/toggle/<id>`, and `/delete/<id>` on port `5000`.
- `init.sql` - SQL initialization script creating `tasks_db` and the `tasks` table.
- `requirements.txt` - Python dependencies.

- `Dockerfile` - Builds the Flask application Docker image.

- `compose.yaml` - Defines the `web` and `db` services, environment variables, and persistent volume.

- `Jenkinsfile` - Defines the automated CI/CD pipeline stages.



## Running with Docker

If Docker Compose is available:

```bash

docker compose up -d

Or directly using Docker commands:

docker network inspect cicd-web-project_default >/dev/null 2>&1 || docker network create cicd-web-project_default

docker build -t cicd-web-project-web:latest .



docker run -d \

  --name cicd-web-project-db-1 \

  --network cicd-web-project_default \

  --network-alias db \

  -e MYSQL_ROOT_PASSWORD=secret \

  -e MYSQL_DATABASE=tasks_db \

  -v cicd-web-project_db_data:/var/lib/mysql \

  -v "\$(pwd)/init.sql:/docker-entrypoint-initdb.d/init.sql:ro" \

  mysql:8.4

docker run -d \

  --name cicd-web-project-web-1 \

  --network cicd-web-project_default \

  --restart unless-stopped \

  -p 5000:5000 \

  -e DB_HOST=db \

  -e DB_USER=root \

  -e DB_PASSWORD=secret \

  -e DB_NAME=tasks_db \

  cicd-web-project-web:latest

Access the application at: http://<server-ip>:5000

Jenkins CI/CD Pipeline

The Jenkinsfile automates the workflow on every push to main (via pollSCM('H/5 * * * *')):

Checkout: Pulls the latest code from GitHub.

Test: Validates Python syntax (python3 -m py_compile app.py).

Build: Builds and tags the Docker image (cicd-web-project-web:${BUILD_NUMBER} and latest).

Deploy: Ensures the MySQL container and Docker network are running, deploys the updated web container on port 5000, and verifies health with curl -f http://localhost:5000



 

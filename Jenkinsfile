pipeline {

    agent any



    options {

        buildDiscarder(logRotator(numToKeepStr: '10'))

        timestamps()

    }



    stages {

        stage('Checkout') {

            steps {

                checkout scm

                sh 'git log -1 --oneline'

            }

        }



        stage('Test') {

            steps {

                sh 'python3 -m py_compile app.py'

            }

        }

	
	stage('Build') {

            steps {

                sh 'docker build -t cicd-web-project-web:${BUILD_NUMBER} -t cicd-web-project-web:latest .'

            }

        }



        stage('Deploy') {

            steps {

                sh '''

                    docker network inspect cicd-web-project_default >/dev/null 2>&1 || docker network create cicd-web-project_default



                    if ! docker ps -q -f name=^/cicd-web-project-db-1$ | grep -q .; then

                        docker rm -f cicd-web-project-db-1 2>/dev/null || true

                        docker run -d \

                          --name cicd-web-project-db-1 \

                          --network cicd-web-project_default \

                          --network-alias db \

                          -e MYSQL_ROOT_PASSWORD=secret \

                          -e MYSQL_DATABASE=tasks_db \

                          -v cicd-web-project_db_data:/var/lib/mysql \

                          -v "$(pwd)/init.sql:/docker-entrypoint-initdb..d/init.sql:ro" \

                          mysql:8.4
			sleep 12

                    fi
		     docker rm -f cicd-web-project-web-1 2>/dev/null || true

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



                    sleep 3

                    curl -f http://localhost:5000 >/dev/null

                '''

            }

        }

    }

    post {

        success {

            echo 'Pipeline finished successfully.'

        }

        failure {

            echo 'Pipeline failed. Check Console Output.'

        }

    }

}	      
        

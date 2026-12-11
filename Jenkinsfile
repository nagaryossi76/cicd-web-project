pipeline {

    agent any



    options {

        buildDiscarder(logRotator(numToKeepStr: '10'))

        timestamps()

    }



    environment {

        IMAGE_NAME = 'cicd-web-project-web'

        WEB_CONTAINER = 'cicd-web-project-web-1'

        DB_CONTAINER = 'cicd-web-project-db-1'

        NETWORK_NAME = 'cicd-web-project_default'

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

                sh "docker build -t ${IMAGE_NAME}:${BUILD_NUMBER} -t ${IMAGE_NAME}:latest ."

            }

        }

	
	stage('Deploy') {

            steps {

                sh '''

                    docker network inspect ${NETWORK_NAME} >/dev/null 2>&1 || docker network create ${NETWORK_NAME}



                    if ! docker ps -q -f name=^/${DB_CONTAINER}$ | grep -q .; then

                        docker rm -f ${DB_CONTAINER} 2>/dev/null || true

                        docker run -d \

                          --name ${DB_CONTAINER} \

                          --network ${NETWORK_NAME} \

                          --network-alias db \

                          -e MYSQL_ROOT_PASSWORD=secret \

                          -e MYSQL_DATABASE=tasks_db \

                          -v cicd-web-project_db_data:/var/lib/mysql \

                          -v "$(pwd)/init.sql:/docker-entrypoint-initdb.d/init.sql:ro" \

                          mysql:8.4

                        sleep 12

                    fi

		    docker rm -f ${WEB_CONTAINER} 2>/dev/null || true

                    docker run -d \

                      --name ${WEB_CONTAINER} \

                      --network ${NETWORK_NAME} \

                      --restart unless-stopped \

                      -p 5000:5000 \

                      -e DB_HOST=db \

                      -e DB_USER=root \

                      -e DB_PASSWORD=secret \

                      -e DB_NAME=tasks_db \

                      ${IMAGE_NAME}:latest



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

pipeline {
    agent any

    options {
        timeout(time: 10, unit: 'MINUTES')
    }

    environment {
        AWS_ACCESS_KEY_ID = "aws-floci"
        AWS_SECRET_ACCESS_KEY = "aws-floci-secret"
        AWS_DEFAULT_REGION = "us-east-1"
        FLOCI_ENDPOINT = 'http://floci:4566'
    }

    stages {
        stage("Checkout") {
            steps { 
                sh 'cp -r /mnt/project/* .'
             }
        }

        stage('Install UV and python dependencies') {
            steps {
                script {
                    env.PATH = "/var/jenkins_home/.local/bin:${env.PATH}"
                }
                
                sh 'command -v uv || curl -LsSf https://astral.sh/uv/install.sh | sh'
                dir('project') {
                    sh 'uv sync --frozen'
                }
            }
        }
        
        stage("Install terraform") {
            steps {
                sh '''
                    mkdir -p "$HOME/.local/bin"
                    cd "$HOME/.local/bin"

                    if [ ! -x terraform ]; then
                        curl -fsSLo terraform.zip "https://releases.hashicorp.com/terraform/1.9.8/terraform_1.9.8_linux_aarch64.zip"
                        unzip -o terraform.zip
                        rm terraform.zip
                    fi

                    ./terraform version
                '''
            }
        }
        
        stage("Install docker") {
            steps {
                sh '''
                    mkdir -p "$HOME/.local/bin"
                    cd "$HOME/.local/bin"

                    if [ ! -x docker ]; then
                        curl -fsSL -o docker.tgz "https://download.docker.com/linux/static/stable/aarch64/docker-27.3.1.tgz"
                        tar -xzf docker.tgz
                        mv docker/docker . #move docker cli 
                        rm -rf docker docker.tgz #remove everything else
                    fi

                    ./docker --version
                '''
            }
        }
        
        stage("Install aws cli") {
            steps {
                sh '''
                    mkdir -p "$HOME/.local/bin" "$HOME/.local/aws-cli"
                    cd "$HOME/.local"

                    curl -fsSLo awscliv2.zip "https://awscli.amazonaws.com/awscli-exe-linux-aarch64.zip"
                    unzip -q awscliv2.zip

                    ./aws/install -i "$HOME/.local/aws-cli" -b "$HOME/.local/bin" --update

                    rm -rf aws awscliv2.zip
                    
                    ./bin/aws --version
                '''
            }
        }

        stage("Verify floci is running") {
            steps {
                sh 'curl -so /dev/null -w "%{http_code}" http://floci:4566'
            }
        }

        stage("Initialize ECR") {
            steps {
                dir("infra") {
                    sh 'terraform init -input=false'
                    sh 'terraform apply -auto-approve -input=false -target=aws_ecr_repository.img_repo'
                    script {
                        env.ECR_URL = sh(script: 'terraform output -raw ecr_repository_url', returnStdout: true).trim()
                        env.GROUP_ID = sh(script: 'aws sts get-caller-identity --endpoint-url "$FLOCI_ENDPOINT" --query Account --output text', returnStdout: true).trim()
                        env.ECR_URL = "localhost:4566/${GROUP_ID}/${AWS_DEFAULT_REGION}/img_repo"
                        sh 'echo "ECR_URL=$ECR_URL"'
                    }
                }
            }
        }
        
        stage("Build image") {
            steps {
                script {
                    env.IMAGE_TAG = "build-${env.BUILD_NUMBER}"
                }
                dir("project"){
                    sh 'docker build -t "$ECR_URL:core-$IMAGE_TAG" lambdas/core'
                    sh 'docker build -t "$ECR_URL:order-processor-$IMAGE_TAG" lambdas/order_processor'
                }
            }
        }

        stage("Scan image"){
            steps {
                sh '''
                    for IMG in core order-processor; do
                        docker run --rm \
                            -v /var/run/docker.sock:/var/run/docker.sock \
                            -v trivy-cache:/root/.cache/ \
                            aquasec/trivy image \
                                --scanners vuln \
                                --severity CRITICAL \
                                --ignore-unfixed \
                                --exit-code 1 \
                                "$ECR_URL:$IMG-$IMAGE_TAG"
                    done
                '''
            }
        }

        stage("Push image to ECR"){
            steps {
                sh '''
                    aws ecr get-login-password --endpoint-url "$FLOCI_ENDPOINT" --region us-east-1 \
                        | docker login --username AWS --password-stdin localhost:4566

                    docker push "$ECR_URL:core-$IMAGE_TAG"
                    docker push "$ECR_URL:order-processor-$IMAGE_TAG"
                '''
            }
        }

        stage('Deploy infrastructure') {
            steps {
                dir('infra') {
                    sh 'terraform apply -auto-approve -input=false -var image_tag=$IMAGE_TAG'
                    script {
                        env.APIGATEWAY_URL = sh(script: 'terraform output -raw apigateway_url', returnStdout: true).trim()
                        env.API_ID = env.APIGATEWAY_URL.replaceFirst('^https://', '').tokenize('.')[0]
                        echo "API_ID=${env.API_ID}"
                    }
                }
            }
        }

        stage("Add seed data") {
            steps {
                dir("project/script") {
                    sh 'uv run --frozen python seed_data.py'
                }
            }
        }
        

        stage ("API testing") {
            steps {
                dir('project/script') {
                    sh '''
                        BASE_URL="$FLOCI_ENDPOINT/restapis/$API_ID/dev/_user_request_" #API URL

                        for i in $(seq 1 12); do
                            CODE=$(curl -so /dev/null -w "%{http_code}" "$BASE_URL/products")

                            echo "Attempt $i: HTTP $CODE"

                            [ "$CODE" = "200" ] && break
                            sleep 5
                        done

                        BASE_URL="$BASE_URL" uv run --frozen pytest -v test_api.py
                    '''
                }
            }
        }

        stage("Deploy frontend") {
            steps {
                sh '''
                    API_URL="http://localhost:4566/restapis/$API_ID/dev/_user_request_"

                    sed -i "s|const API_URL = \\"\\";|const API_URL = \\"$API_URL\\";|" frontend/*.html

                    aws s3 sync frontend/ s3://order-system-website \
                        --endpoint-url "$FLOCI_ENDPOINT" \
                        --delete \
                        --exclude "*" --include "*.html"
                '''
            }
        }
    }
}
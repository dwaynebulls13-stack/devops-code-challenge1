
pipeline {
    agent any

    environment {
        AWS_REGION = 'us-east-2'
        AWS_ACCOUNT_ID = '147885328585'

        FRONTEND_REPO = '147885328585.dkr.ecr.us-east-2.amazonaws.com/devops-challenge-frontend'
        BACKEND_REPO  = '147885328585.dkr.ecr.us-east-2.amazonaws.com/devops-challenge-backend'

        ECS_CLUSTER = 'devops-challenge-cluster'
        FRONTEND_SERVICE = 'devops-challenge-frontend-service'
        BACKEND_SERVICE = 'devops-challenge-backend-service'
    }

    stages {
        stage('Checkout code') {
            steps {
                checkout scm
            }
        }

        stage('Build Docker images') {
            steps {
                script {
                    env.IMAGE_TAG = "build-${env.BUILD_NUMBER}"

                    sh '''
                        set -eu
                        docker build -t "$FRONTEND_REPO:$IMAGE_TAG" ./frontend
                        docker build -t "$BACKEND_REPO:$IMAGE_TAG" ./backend
                    '''
                }
            }
        }

        stage('Push images to ECR') {
            steps {
                sh '''
                    set -eu

                    aws ecr get-login-password --region "$AWS_REGION" |
                        docker login --username AWS --password-stdin \
                        "$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com"

                    docker push "$FRONTEND_REPO:$IMAGE_TAG"
                    docker push "$BACKEND_REPO:$IMAGE_TAG"
                '''
            }
        }

        stage('Register new ECS task definitions') {
            steps {
                sh '''
                    set -eu

                    for APP in frontend backend; do
                        if [ "$APP" = "frontend" ]; then
                            SERVICE="$FRONTEND_SERVICE"
                            IMAGE="$FRONTEND_REPO:$IMAGE_TAG"
                        else
                            SERVICE="$BACKEND_SERVICE"
                            IMAGE="$BACKEND_REPO:$IMAGE_TAG"
                        fi

                        aws ecs describe-services \
                            --cluster "$ECS_CLUSTER" \
                            --services "$SERVICE" \
                            --region "$AWS_REGION" \
                            --query 'services[0].taskDefinition' \
                            --output text > "$APP-current-arn.txt"

                        TASK_ARN=$(cat "$APP-current-arn.txt")

                        aws ecs describe-task-definition \
                            --task-definition "$TASK_ARN" \
                            --region "$AWS_REGION" \
                            --query 'taskDefinition' \
                            --output json > "$APP-current-task.json"

                        APP="$APP" IMAGE="$IMAGE" python3 - <<'PY'
import json
import os

app = os.environ["APP"]
image = os.environ["IMAGE"]

with open(f"{app}-current-task.json") as f:
    task = json.load(f)

allowed = {
    "family",
    "taskRoleArn",
    "executionRoleArn",
    "networkMode",
    "containerDefinitions",
    "volumes",
    "placementConstraints",
    "requiresCompatibilities",
    "cpu",
    "memory",
    "pidMode",
    "ipcMode",
    "proxyConfiguration",
    "inferenceAccelerators",
    "ephemeralStorage",
    "runtimePlatform"
}

task = {key: value for key, value in task.items()
        if key in allowed}

containers = task["containerDefinitions"]

if len(containers) != 1:
    raise RuntimeError(
        f"Expected one {app} container; found {len(containers)}"
    )

containers[0]["image"] = image

with open(f"{app}-new-task.json", "w") as f:
    json.dump(task, f)
PY

                        aws ecs register-task-definition \
                            --cli-input-json "file://$APP-new-task.json" \
                            --region "$AWS_REGION" \
                            --query 'taskDefinition.taskDefinitionArn' \
                            --output text > "$APP-new-arn.txt"
                    done
                '''
            }
        }

        stage('Update ECS services') {
            steps {
                sh '''
                    set -eu

                    FRONTEND_TASK=$(cat frontend-new-arn.txt)
                    BACKEND_TASK=$(cat backend-new-arn.txt)

                    aws ecs update-service \
                        --cluster "$ECS_CLUSTER" \
                        --service "$FRONTEND_SERVICE" \
                        --task-definition "$FRONTEND_TASK" \
                        --region "$AWS_REGION" \
                        --query 'service.taskDefinition' \
                        --output text

                    aws ecs update-service \
                        --cluster "$ECS_CLUSTER" \
                        --service "$BACKEND_SERVICE" \
                        --task-definition "$BACKEND_TASK" \
                        --region "$AWS_REGION" \
                        --query 'service.taskDefinition' \
                        --output text

                    aws ecs wait services-stable \
                        --cluster "$ECS_CLUSTER" \
                        --services "$FRONTEND_SERVICE" "$BACKEND_SERVICE" \
                        --region "$AWS_REGION"

                    echo "ECS services reached a stable state."
                '''
            }
        }
    }

    post {
        success {
            echo 'CI/CD pipeline completed successfully.'
        }
        failure {
            echo 'Pipeline failed. Review the Jenkins Console Output.'
        }
        always {
            deleteDir()
        }
    }
}

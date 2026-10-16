# Overview
This repository contains a React frontend, and an Express backend that the frontend connects to.

# Objective
Deploy the frontend and backend to somewhere publicly accessible over the internet. The AWS Free Tier should be more than sufficient to run this project, but you may use any platform and tooling you'd like for your solution.

Fork this repo as a base. You may change any code in this repository to suit the infrastructure you build in this code challenge.

# Submission
1. A github repo that has been forked from this repo with all your code.
2. Modify this README file with instructions for:
* Any tools needed to deploy your infrastructure
* All the steps needed to repeat your deployment process
* URLs to the your deployed frontend.

# Evaluation
You will be evaluated on the ease to replicate your infrastructure. This is a combination of quality of the instructions, as well as any scripts to automate the overall setup process.

# Setup your environment
Install nodejs. Binaries and installers can be found on nodejs.org.
https://nodejs.org/en/download/

For macOS or Linux, Nodejs can usually be found in your preferred package manager.
https://nodejs.org/en/download/package-manager/

Depending on the Linux distribution, the Node Package Manager `npm` may need to be installed separately.

# Running the project
The backend and the frontend will need to run on separate processes. The backend should be started first.
```
cd backend
npm ci
npm start
```
The backend should response to a GET request on `localhost:8080`.

With the backend started, the frontend can be started.
```
cd frontend
npm ci
npm start
```
The frontend can be accessed at `localhost:3000`. If the frontend successfully connects to the backend, a message saying "SUCCESS" followed by a guid should be displayed on the screen.  If the connection failed, an error message will be displayed on the screen.

# Configuration
The frontend has a configuration file at `frontend/src/config.js` that defines the URL to call the backend. This URL is used on `frontend/src/App.js#12`, where the front end will make the GET call during the initial load of the page.

The backend has a configuration file at `backend/config.js` that defines the host that the frontend will be calling from. This URL is used in the `Access-Control-Allow-Origin` CORS header, read in `backend/index.js#14`

# Optional Extras
The core requirement for this challenge is to get the provided application up and running for consumption over the public internet. That being said, there are some opportunities in this code challenge to demonstrate your skill sets that are above and beyond the core requirement.

A few examples of extras for this coding challenge:
1. Dockerizing the application
2. Scripts to set up the infrastructure
3. Providing a pipeline for the application deployment
4. Running the application in a serverless environment

This is not an exhaustive list of extra features that could be added to this code challenge. At the end of the day, this section is for you to demonstrate any skills you want to show that’s not captured in the core requirement.

## AWS Infrastructure Deployment with Terraform

This project uses Terraform to provision AWS infrastructure in the `us-east-2` region.

### Prerequisites

Before deploying, install and configure:

- Git
- Docker Desktop or Docker Engine
- Terraform
- AWS CLI
- An AWS account with permissions to create the required resources

Configure AWS CLI credentials:

```powershell
aws configure
```

Verify AWS authentication:

```powershell
aws sts get-caller-identity
```

### Configure Terraform Variables

Navigate to the Terraform directory:

```powershell
cd terraform
```

Create a `terraform.tfvars` file containing:

```hcl
aws_region           = "us-east-2"
jenkins_instance_type = "c7i-flex.large"
jenkins_admin_cidr   = "YOUR_PUBLIC_IP/32"
```

Replace `YOUR_PUBLIC_IP` with your own public IPv4 address.

The `/32` CIDR restriction limits administrative access to a single IP address.

### Initialize and Deploy Infrastructure

Initialize Terraform:

```powershell
terraform init
```

Validate the configuration:

```powershell
terraform validate
```

Review the infrastructure changes:

```powershell
terraform plan
```

Apply the configuration:

```powershell
terraform apply
```

Review the proposed changes and enter `yes` to approve the deployment.

Terraform provisions the project's AWS networking, security groups, Application Load Balancer, Amazon ECR repositories, ECS Fargate resources, CloudWatch logging, IAM permissions, Jenkins EC2 infrastructure, and autoscaling configuration.

**Important:** AWS resources may incur charges. The Jenkins EC2 instance and other resources should not be assumed to qualify for the AWS Free Tier. Review the Terraform plan and AWS pricing before deployment.

## Jenkins CI/CD Pipeline

This project uses Jenkins to automate Docker image builds and deployments to AWS ECS Fargate.

### Jenkins Infrastructure

Jenkins runs on an Amazon EC2 instance provisioned through Terraform.

The pipeline uses:

- Jenkins Pipeline
- GitHub source control
- Docker
- AWS CLI
- Amazon Elastic Container Registry (ECR)
- Amazon Elastic Container Service (ECS Fargate)
- Python 3 for updating ECS task definitions

### Jenkins Setup

1. Provision the AWS infrastructure using Terraform.
2. Connect to the Jenkins EC2 instance using SSH.
3. Access the Jenkins dashboard through an SSH tunnel that forwards local port `8081` to the Jenkins server's port `8080`.
4. Complete the Jenkins initial setup and install the required plugins, including Pipeline and Git support.
5. Create a Jenkins Pipeline job named `devops-challenge-cicd`.
6. Configure the job to use **Pipeline script from SCM**.
7. Select **Git** as the SCM and enter the private GitHub repository URL:

   `https://github.com/dwaynebulls13-stack/devops-code-challenge1.git`

8. Configure Jenkins with a GitHub personal access token credential named `github-PAT`, granting the necessary repository access.
9. Set the branch to `*/main` and the script path to `Jenkinsfile`.
10. Enable **Poll SCM** with this schedule:

   `H/5 * * * *`

   Jenkins checks for repository changes approximately every five minutes.

### AWS Authentication

The Jenkins EC2 instance uses an IAM instance role to authenticate with AWS.

The role provides the permissions needed to push Docker images to Amazon ECR, retrieve and register ECS task definitions, and update ECS services.

AWS access keys are not hardcoded in the Jenkinsfile.

### Automated Deployment Process

When Jenkins detects a new commit on the `main` branch, it executes the following stages:

**Stage 1 — Checkout Code**

Jenkins retrieves the latest source code from GitHub.

**Stage 2 — Build Docker Images**

Jenkins builds separate Docker images for the React frontend and Express backend.

Each image receives a unique build tag, such as `build-4`.

**Stage 3 — Push Images to Amazon ECR**

Jenkins authenticates with Amazon ECR using the AWS CLI and pushes both images to their respective repositories:

- `devops-challenge-frontend`
- `devops-challenge-backend`

**Stage 4 — Register ECS Task Definitions**

Jenkins retrieves the existing ECS task definitions, updates their container image references, and registers new task definition revisions.

**Stage 5 — Deploy to ECS Fargate**

Jenkins updates both ECS services to use the new task definition revisions:

- `devops-challenge-frontend-service`
- `devops-challenge-backend-service`

The pipeline waits until both ECS services reach a stable state before reporting success.

### Deployment Verification

The Jenkins pipeline was tested successfully. Build #4 completed, and both ECS services reached a stable state.

The deployed React application displayed `SUCCESS` followed by a generated GUID, confirming that the frontend could communicate with the backend.

### Application URL

The deployed application can be accessed at:

http://devops-challenge-alb-1818376974.us-east-2.elb.amazonaws.com/

The URL uses HTTP because HTTPS has not been configured for the Application Load Balancer.

**Note:** The application is accessible only while the required AWS infrastructure is running. The AWS account ID, ECR repository addresses, and ALB DNS name are specific to this deployment and must be updated when recreating the infrastructure in another AWS account.

## Load Testing and ECS Auto Scaling Results

### Objective

Evaluate the performance of the deployed React frontend under increasing traffic and observe how AWS ECS Fargate responds.

### Load Testing Tool

Siege 4.0.7 was used to generate HTTP traffic against the public Application Load Balancer.

Siege was installed inside a temporary Ubuntu 24.04 Docker container, allowing load testing from a Windows development environment without installing Siege directly on Windows.

### Initial Load Test

The first test used 5 concurrent users for approximately 15 seconds.

**Results:**

| Metric | Result |
|---|---|
| Concurrent users requested | 5 |
| Duration | 14.19 seconds |
| Successful transactions | 576 |
| Failed transactions | 0 |
| Availability | 100% |
| Average response time | 0.12 seconds |
| Transaction rate | 40.59 transactions/second |

The application successfully handled all requests during the initial test.

### High-Concurrency Load Test

The second test used 250 concurrent users for approximately 2 minutes.

The following command was executed:

```powershell
docker run --rm ubuntu:24.04 bash -c "apt-get update -qq && apt-get install -y -qq siege && siege -c 250 -t 2M http://devops-challenge-alb-1818376974.us-east-2.elb.amazonaws.com/"
```

**Results:**

| Metric | Result |
|---|---|
| Concurrent users requested | 250 |
| Duration | 119.55 seconds |
| Successful transactions | 9,418 |
| Failed transactions | 369 |
| Availability | 96.23% |
| Average response time | 1.61 seconds |
| Transaction rate | 78.78 transactions/second |
| Longest completed transaction | 24.73 seconds |
| Average observed concurrency | 127.06 |

Siege reported connection timeouts during the high-concurrency test. Although most requests succeeded, the increased load reduced availability and increased response times.

### ECS Auto Scaling Configuration

The frontend ECS service was configured with the following settings:

| Setting | Value |
|---|---|
| Minimum tasks | 1 |
| Maximum tasks | 4 |
| CPU utilization target | 50% |
| Scaling policy | Target tracking |
| Scale-in | Enabled |

### CloudWatch and ECS Observations

After the load test, AWS ECS and Application Load Balancer metrics were reviewed.

- Frontend CPU utilization remained low, with a maximum visible reading of approximately 2.75%.
- Backend CPU utilization remained low, with a maximum visible reading of approximately 0.69%.
- Backend memory utilization remained approximately 2.05%–2.25%.
- The frontend service had one running task when inspected.
- No scale-out event was identified in the reviewed scaling activity.
- The Application Load Balancer showed low target response times.
- The reviewed ALB metrics did not show recorded HTTP 5XX errors, although some charts displayed no data.

The ECS scaling activity included an `AlreadyAtDesiredCapacity` message, indicating that a scale-in action could not reduce the service below its configured minimum of one task.

### Findings and Lessons Learned

The application successfully processed thousands of requests during the 250-user load test, but 369 requests failed.

CPU and memory utilization remained low, and the CPU-based autoscaling policy did not visibly trigger a scale-out event.

These observations suggest that CPU utilization alone may not fully represent application performance under heavy concurrent traffic.

Possible causes of the failed requests include connection handling, networking, load-generator limitations, or other bottlenecks. The exact cause was not established during this test.

The test targeted the frontend root URL (`/`), rather than the backend API endpoint (`/api/`), so it primarily evaluated frontend HTTP request handling.

### Future Improvements

Potential improvements include:

- Investigating connection timeouts and load-generator capacity.
- Testing the backend API endpoint separately.
- Evaluating alternative autoscaling metrics, such as Application Load Balancer requests per target.
- Monitoring ECS task counts and CloudWatch metrics throughout future tests.
- Repeating controlled load tests after any performance or scaling configuration changes.

### Conclusion

The load test demonstrated that the application was publicly accessible and could handle thousands of HTTP requests. It also identified performance degradation under high concurrency.

The results provide a baseline for future performance testing, troubleshooting, and autoscaling improvements.
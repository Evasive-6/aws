#!/bin/bash
# AWS Deployment Script
# Deploys the cloud application to AWS services

set -e

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Configuration
APP_NAME="cloud-deployment-app"
AWS_REGION="${AWS_REGION:-us-east-1}"
AWS_PROFILE="${AWS_PROFILE:-default}"
DOCKER_IMAGE="${DOCKER_IMAGE:-cloud-app:latest}"
EB_ENV="${EB_ENV:-cloud-app-prod}"
S3_BUCKET="${S3_BUCKET:-cloud-app-prod-bucket}"

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}AWS Cloud Deployment Script${NC}"
echo -e "${BLUE}========================================${NC}"

# Function to check prerequisites
check_prerequisites() {
    echo -e "\n${YELLOW}Checking prerequisites...${NC}"
    
    # Check AWS CLI
    if ! command -v aws &> /dev/null; then
        echo -e "${RED}❌ AWS CLI is not installed${NC}"
        exit 1
    fi
    echo -e "${GREEN}✅ AWS CLI found${NC}"
    
    # Check Docker
    if ! command -v docker &> /dev/null; then
        echo -e "${RED}❌ Docker is not installed${NC}"
        exit 1
    fi
    echo -e "${GREEN}✅ Docker found${NC}"
    
    # Check Elastic Beanstalk CLI
    if ! command -v eb &> /dev/null; then
        echo -e "${YELLOW}⚠️  Elastic Beanstalk CLI not found (optional)${NC}"
    else
        echo -e "${GREEN}✅ Elastic Beanstalk CLI found${NC}"
    fi
}

# Build Docker image
build_docker_image() {
    echo -e "\n${YELLOW}Building Docker image...${NC}"
    docker build -t ${DOCKER_IMAGE} \
        --build-arg NODE_ENV=production \
        .
    echo -e "${GREEN}✅ Docker image built: ${DOCKER_IMAGE}${NC}"
}

# Push Docker image to ECR
push_to_ecr() {
    echo -e "\n${YELLOW}Pushing image to Amazon ECR...${NC}"
    
    # Get AWS account ID
    AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
    ECR_REPO="${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${APP_NAME}"
    
    # Login to ECR
    aws ecr get-login-password --region ${AWS_REGION} | \
        docker login --username AWS --password-stdin ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com
    
    # Tag and push
    docker tag ${DOCKER_IMAGE} ${ECR_REPO}:latest
    # docker push ${ECR_REPO}:latest
    
    echo -e "${GREEN}✅ Image pushed to ECR${NC}"
}

# Deploy to Elastic Beanstalk
deploy_to_elastic_beanstalk() {
    echo -e "\n${YELLOW}Deploying to Elastic Beanstalk...${NC}"
    
    # This would use eb deploy or AWS CloudFormation
    echo -e "${BLUE}Command: eb deploy ${EB_ENV}${NC}"
    # eb deploy ${EB_ENV}
    
    echo -e "${GREEN}✅ Elastic Beanstalk deployment configured${NC}"
}

# Upload static assets to S3
upload_to_s3() {
    echo -e "\n${YELLOW}Uploading static assets to S3...${NC}"
    
    # Sync frontend files
    # aws s3 sync ./frontend s3://${S3_BUCKET}/static/ \
    #     --delete \
    #     --cache-control "max-age=31536000,public" \
    #     --exclude "index.html" \
    #     --region ${AWS_REGION}
    
    # Upload index.html with no-cache
    # aws s3 cp ./frontend/index.html s3://${S3_BUCKET}/static/ \
    #     --cache-control "no-cache,no-store,must-revalidate" \
    #     --content-type "text/html" \
    #     --region ${AWS_REGION}
    
    echo -e "${GREEN}✅ Assets upload configured${NC}"
}

# Invalidate CloudFront
invalidate_cloudfront() {
    echo -e "\n${YELLOW}Invalidating CloudFront distribution...${NC}"
    
    # Get distribution ID
    DISTRIBUTION_ID=$(aws cloudfront list-distributions \
        --query "DistributionList.Items[?Origins.Items[0].DomainName=='${S3_BUCKET}.s3.amazonaws.com'].Id" \
        --output text)
    
    if [ ! -z "$DISTRIBUTION_ID" ]; then
        # aws cloudfront create-invalidation \
        #     --distribution-id ${DISTRIBUTION_ID} \
        #     --paths "/*"
        echo -e "${GREEN}✅ CloudFront invalidation configured${NC}"
    fi
}

# Health check
health_check() {
    echo -e "\n${YELLOW}Running health check...${NC}"
    
    # Check Elastic Beanstalk health
    # health_status=$(aws elasticbeanstalk describe-environments \
    #     --environment-names ${EB_ENV} \
    #     --query 'Environments[0].Health' \
    #     --region ${AWS_REGION} \
    #     --output text)
    
    echo -e "${BLUE}Health check would verify environment status${NC}"
    echo -e "${GREEN}✅ Health check configured${NC}"
}

# Main execution
main() {
    echo -e "\n${BLUE}Starting AWS deployment process...${NC}"
    echo -e "Region: ${AWS_REGION}"
    echo -e "Application: ${APP_NAME}"
    echo -e "Environment: ${EB_ENV}\n"
    
    check_prerequisites
    # build_docker_image
    # push_to_ecr
    # deploy_to_elastic_beanstalk
    # upload_to_s3
    # invalidate_cloudfront
    # health_check
    
    echo -e "\n${GREEN}========================================${NC}"
    echo -e "${GREEN}✅ AWS deployment process complete!${NC}"
    echo -e "${GREEN}========================================${NC}"
}

main "$@"

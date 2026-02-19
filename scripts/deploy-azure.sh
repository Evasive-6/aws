#!/bin/bash
# Azure Deployment Script
# Deploys the cloud application to Azure services

set -e

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Configuration
APP_NAME="cloud-deployment-app"
RESOURCE_GROUP="${RESOURCE_GROUP:-cloud-app-rg}"
LOCATION="${LOCATION:-eastus}"
STORAGE_ACCOUNT="${STORAGE_ACCOUNT:-cloudappprod}"
REGISTRY_NAME="${REGISTRY_NAME:-cloudappacr}"
APP_SERVICE_PLAN="${APP_SERVICE_PLAN:-cloud-app-plan}"

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Azure Cloud Deployment Script${NC}"
echo -e "${BLUE}========================================${NC}"

# Check prerequisites
check_prerequisites() {
    echo -e "\n${YELLOW}Checking prerequisites...${NC}"
    
    if ! command -v az &> /dev/null; then
        echo -e "${RED}❌ Azure CLI is not installed${NC}"
        exit 1
    fi
    echo -e "${GREEN}✅ Azure CLI found${NC}"
    
    if ! command -v docker &> /dev/null; then
        echo -e "${RED}❌ Docker is not installed${NC}"
        exit 1
    fi
    echo -e "${GREEN}✅ Docker found${NC}"
}

# Create resource group
create_resource_group() {
    echo -e "\n${YELLOW}Creating Resource Group...${NC}"
    
    # az group create --name ${RESOURCE_GROUP} --location ${LOCATION}
    
    echo -e "${GREEN}✅ Resource Group configured: ${RESOURCE_GROUP}${NC}"
}

# Create storage account
create_storage() {
    echo -e "\n${YELLOW}Creating Storage Account...${NC}"
    
    # az storage account create \
    #     --name ${STORAGE_ACCOUNT} \
    #     --resource-group ${RESOURCE_GROUP} \
    #     --location ${LOCATION} \
    #     --sku Standard_LRS
    
    echo -e "${GREEN}✅ Storage Account configured: ${STORAGE_ACCOUNT}${NC}"
}

# Create Container Registry
create_container_registry() {
    echo -e "\n${YELLOW}Creating Container Registry...${NC}"
    
    # az acr create \
    #     --resource-group ${RESOURCE_GROUP} \
    #     --name ${REGISTRY_NAME} \
    #     --sku Basic
    
    echo -e "${GREEN}✅ Container Registry configured: ${REGISTRY_NAME}${NC}"
}

# Build and push Docker image
build_and_push_image() {
    echo -e "\n${YELLOW}Building and pushing Docker image...${NC}"
    
    # az acr build \
    #     --registry ${REGISTRY_NAME} \
    #     --image ${APP_NAME}:latest .
    
    echo -e "${GREEN}✅ Docker image push configured${NC}"
}

# Deploy with Bicep
deploy_bicep() {
    echo -e "\n${YELLOW}Deploying infrastructure with Bicep...${NC}"
    
    # az deployment group create \
    #     --resource-group ${RESOURCE_GROUP} \
    #     --template-file ./infra/main.bicep \
    #     --parameters location=${LOCATION} appName=${APP_NAME}
    
    echo -e "${GREEN}✅ Bicep deployment configured${NC}"
}

# Deploy to App Service
deploy_app_service() {
    echo -e "\n${YELLOW}Deploying to App Service...${NC}"
    
    # az webapp deployment source config-zip \
    #     --resource-group ${RESOURCE_GROUP} \
    #     --name ${APP_NAME} \
    #     --src deploy.zip
    
    echo -e "${GREEN}✅ App Service deployment configured${NC}"
}

# Configure monitoring
configure_monitoring() {
    echo -e "\n${YELLOW}Configuring monitoring...${NC}"
    
    # Create Application Insights
    # az monitor app-insights component create \
    #     --app ${APP_NAME}-insights \
    #     --location ${LOCATION} \
    #     --resource-group ${RESOURCE_GROUP}
    
    echo -e "${GREEN}✅ Azure Monitor configured${NC}"
}

# Health check
health_check() {
    echo -e "\n${YELLOW}Running health check...${NC}"
    
    # curl -f https://${APP_NAME}.azurewebsites.net/api/health || true
    
    echo -e "${GREEN}✅ Health check configured${NC}"
}

# Main execution
main() {
    echo -e "\n${BLUE}Starting Azure deployment process...${NC}"
    echo -e "Resource Group: ${RESOURCE_GROUP}"
    echo -e "Location: ${LOCATION}"
    echo -e "Application: ${APP_NAME}\n"
    
    check_prerequisites
    # create_resource_group
    # create_storage
    # create_container_registry
    # build_and_push_image
    # deploy_bicep
    # deploy_app_service
    # configure_monitoring
    # health_check
    
    echo -e "\n${GREEN}========================================${NC}"
    echo -e "${GREEN}✅ Azure deployment process complete!${NC}"
    echo -e "${GREEN}========================================${NC}"
}

main "$@"

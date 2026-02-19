#!/bin/bash
# Health check and monitoring script for the cloud deployment application
# Checks endpoint availability, performance, and container health

set -e

# Color codes
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Configuration
API_URL="${API_URL:-http://localhost:5000}"
TIMEOUT=10
THRESHOLD_MS=500

echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   Application Health Check Monitor    ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
echo ""

# Function to check endpoint
check_endpoint() {
    local name=$1
    local endpoint=$2
    local method=${3:-GET}
    
    echo -ne "${YELLOW}Checking ${name}...${NC} "
    
    # Measure response time
    start_time=$(date +%s%3N)
    
    if response=$(curl -s -w "\n%{http_code}" \
        -X ${method} \
        "${API_URL}${endpoint}" \
        --max-time ${TIMEOUT} 2>/dev/null); then
        
        http_code=$(echo "$response" | tail -n 1)
        body=$(echo "$response" | head -n -1)
        
        end_time=$(date +%s%3N)
        response_time=$((end_time - start_time))
        
        if [ "$http_code" = "200" ] || [ "$http_code" = "201" ]; then
            if [ $response_time -lt $THRESHOLD_MS ]; then
                echo -e "${GREEN}✅ OK (${response_time}ms)${NC}"
                return 0
            else
                echo -e "${YELLOW}⚠️  SLOW (${response_time}ms)${NC}"
                return 0
            fi
        else
            echo -e "${RED}❌ FAILED (HTTP ${http_code})${NC}"
            return 1
        fi
    else
        echo -e "${RED}❌ TIMEOUT${NC}"
        return 1
    fi
}

# Function to display system info
display_system_info() {
    echo -e "\n${BLUE}System Information:${NC}"
    
    if command -v docker &> /dev/null; then
        echo -ne "  Docker: "
        docker --version 2>/dev/null | awk '{print $3}'
    fi
    
    if command -v docker-compose &> /dev/null; then
        echo -ne "  Docker Compose: "
        docker-compose --version 2>/dev/null | awk '{print $3}'
    fi
    
    echo -ne "  Node Version: "
    node --version 2>/dev/null || echo "Not installed"
}

# Function to check container status
check_containers() {
    echo -e "\n${BLUE}Container Status:${NC}"
    
    if docker ps --filter "name=cloud" --format "table {{.Names}}\t{{.Status}}" | grep -q cloud; then
        docker ps --filter "name=cloud" --format "table {{.Names}}\t{{.Status}}"
    else
        echo "No cloud containers running"
    fi
}

# Function to check system resources
check_system_resources() {
    echo -e "\n${BLUE}System Resources:${NC}"
    
    if command -v docker &> /dev/null; then
        echo "Docker Memory Usage:"
        docker stats --no-stream --format "table {{.Container}}\t{{.MemUsage}}" 2>/dev/null | head -5 || echo "  Unable to retrieve"
    fi
}

# Function to display API response
display_api_response() {
    echo -e "\n${BLUE}API Health Response:${NC}"
    
    if response=$(curl -s "${API_URL}/api/health" 2>/dev/null); then
        echo "$response" | jq . 2>/dev/null || echo "$response"
    else
        echo -e "${RED}Unable to fetch health endpoint${NC}"
    fi
}

# Main checks
check_endpoint "Health Endpoint" "/api/health" "GET"
check_endpoint "Users Endpoint" "/api/users" "GET"
check_endpoint "Tasks Endpoint" "/api/tasks" "GET"
check_endpoint "Frontend" "/" "GET"

# Display additional information
display_api_response

# Container status
check_containers

# System information
display_system_info

# System resources
check_system_resources

echo -e "\n${BLUE}═══════════════════════════════════════${NC}"
echo -e "${GREEN}✅ Health check complete!${NC}"
echo -e "${BLUE}═══════════════════════════════════════${NC}"

#!/bin/bash

echo "=== WORKSHOP 2 SETUP SCRIPT ==="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}1. Rebuilding Jenkins with Firebase CLI...${NC}"
cd /home/khoand/jenkins-data
docker-compose -f docker-compose.yml -f workshop2/docker-compose.override.yml build jenkins

echo -e "${YELLOW}2. Restarting Jenkins container...${NC}"
docker-compose -f docker-compose.yml -f workshop2/docker-compose.override.yml up -d jenkins

echo -e "${YELLOW}3. Waiting for Jenkins to start...${NC}"
sleep 30

echo -e "${GREEN}✓ Setup completed!${NC}"
echo ""
echo "=== NEXT STEPS ==="
echo "1. Access Jenkins at http://localhost:8080"
echo "2. Create credentials:"
echo "   - 'firebase-token': Your Firebase CI token"
echo "   - 'remote-ssh-key': SSH private key file"
echo "3. Install Slack plugin if not already installed"
echo "4. Configure Slack notification in Jenkins System Settings"
echo "5. Create new Pipeline job with the Jenkinsfile"
echo "6. Configure GitHub webhook for auto-trigger"
echo ""
echo -e "${YELLOW}Credentials setup:${NC}"
echo "• Firebase token: https://firebase.google.com/docs/cli#cli-ci-systems"
echo "• SSH key: Upload the newbie_id_rsa file"
echo "• Slack token: fFs6If2vNs3HBdR4DYOPffOg" 
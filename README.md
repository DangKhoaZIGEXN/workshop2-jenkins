# Workshop 2: CI/CD Pipeline với Jenkins, Firebase và Remote/Local Server

## 🎯 Tổng quan
Workshop này triển khai **CI/CD pipeline hoàn chỉnh** tự động deploy ứng dụng web lên:
- **🔥 Firebase Hosting** (Production environment)
- **🖥️ Remote Server** (CentOS 7 qua SSH - Staging)
- **🐳 Local Container** (Docker container - Development)

## 📋 Kiến trúc CI/CD

```
Developer → Git Push → GitHub Webhook → Jenkins Pipeline
                                           ↓
                                    Build & Test (npm)
                                           ↓
                         ┌─────────────────┼─────────────────┐
                         ↓                 ↓                 ↓
                  Firebase Deploy    Remote Server     Local Container
                  (Production)       (Staging)         (Development)
                         ↓                 ↓                 ↓
                 khoand-workshop2     118.69.34.46      remote-host
                    .web.app          /jenkins/         container
```

## 🛠️ Chuẩn bị

### 1. Source Code
- **Original repo**: `https://github.com/hoangnvh/web-performance-project1-initial`
- **Your repo**: Upload lên GitHub cá nhân (public repo)
- **Branch**: `master` (main branch)

### 2. Firebase Setup
```bash
# Trong Jenkins container (đã có Node.js 20 + Firebase CLI)
docker exec jenkins firebase login:ci --no-localhost

# Tạo project: khoand-workshop2 (hoặc tên khác)
# Copy token để làm credentials
```

### 3. Infrastructure
- **Remote Server**: `118.69.34.46:3334` (user: `newbie`)
- **Local Container**: `remote-host` (CentOS 7 container)
- **SSH Key**: `newbie_id_rsa` (có sẵn)

## 🚀 Cài đặt

### BƯỚC 1: Setup Jenkins với Docker + Firebase CLI

```bash
cd /home/khoand/jenkins-data

# Chạy setup script (rebuild Jenkins với tất cả tools)
./workshop2/setup.sh

# Hoặc manual:
docker-compose -f docker-compose.yml -f workshop2/docker-compose.override.yml build jenkins
docker-compose -f docker-compose.yml -f workshop2/docker-compose.override.yml up -d jenkins
```

### BƯỚC 2: Cấu hình Jenkins UI

#### A. Tạo Credentials (Manage Jenkins > Credentials > Global)

**1. Firebase Token:**
- Kind: `Secret text`
- ID: `firebase-token`
- Secret: `1//0gxAJL8c2etJ1CgYI...` (từ `firebase login:ci`)

**2. SSH Private Key:**
- Kind: `Secret file`
- ID: `remote-ssh-key`
- File: Upload `workshop2/newbie_id_rsa`

#### B. Cài đặt Slack Plugin
1. Manage Jenkins > Plugins > Available → Search: `Slack Notification`
2. Install và restart Jenkins

#### C. Cấu hình Slack Notification
- Manage Jenkins > System > Slack
- **Workspace**: `ventura-vn`
- **Credential**: Tạo Secret text với value `fFs6If2vNs3HBdR4DYOPffOg`
- **Default channel**: `#lnd-2025-workshop`
- Test connection

#### D. Tạo Pipeline Job
1. **New Item** > **Pipeline** > Name: `workshop2-junior`
2. **Pipeline Definition**: "Pipeline script from SCM"
3. **SCM**: Git
4. **Repository URL**: `https://github.com/DangKhoaZIGEXN/workshop2.git`
5. **Branch**: `*/master`
6. **Script Path**: `Jenkinsfile`
7. **Build Triggers**: ✅ **"GitHub hook trigger for GITScm polling"**

#### E. GitHub Webhook (Auto-trigger)
1. GitHub repo > **Settings** > **Webhooks** > **Add webhook**
2. **Payload URL**: `https://your-ngrok-url.ngrok.io/github-webhook/`
3. **Content type**: `application/json`
4. **Which events**: "Just the push event"
5. **Active**: ✅

## 📝 Pipeline Stages

### 1. Checkout
```groovy
checkout scm  // Clone từ GitHub repo
```

### 2. Build
```bash
npm install   // Cài đặt dependencies (424 packages)
```

### 3. Lint/Test
```bash
npm run test:ci  // ESLint + Jest (20 unit tests)
```

### 4. Deploy (Parallel - 3 môi trường đồng thời)

#### A. 🔥 Firebase Deploy (Production)
```bash
firebase deploy --token "$FIREBASE_TOKEN" --only hosting --project=khoand-workshop2
```
**Result**: https://khoand-workshop2.web.app

#### B. 🖥️ Remote Server Deploy (Staging)
```bash
# SSH vào remote server
ssh -i $SSH_KEY newbie@118.69.34.46 -p 3334
# Copy files: index.html, 404.html, css/, js/, images/
# Tạo release folder: /usr/share/nginx/html/jenkins/khoand2/deploy/YYYYMMDD
# Symlink current -> YYYYMMDD
```
**Result**: http://118.69.34.46/jenkins/khoand2/deploy/current/

#### C. 🐳 Local Container Deploy (Development)
```bash
# Deploy vào container remote-host
docker cp files ${LOCAL_CONTAINER}:/usr/share/nginx/html/jenkins/khoand2/deploy/
docker exec ${LOCAL_CONTAINER} ln -s YYYYMMDD current
```

## 🧪 Test Scenarios

### ✅ Scenario 1: Lint Error → Fix
```javascript
// File: js/products.js (line 72)
// Gây lỗi: uncomment dòng này
for (let i = 0; i < 10000000; i++) {
    const temp = Math.sqrt(i) * Math.sqrt(i);  // ← unused variable
}

// Fix: comment lại
// for (let i = 0; i < 10000000; i++) {
//     const temp = Math.sqrt(i) * Math.sqrt(i);
// }
```

### ✅ Scenario 2: Unit Test Fail → Fix
```javascript
// File: js/main.js (line 3)
// Gây lỗi: đổi từ 20 → 200
let vat = 200;  // ← Test expect 20%, sẽ fail

// Fix: đổi lại
let vat = 20;   // ← Pass
```

### ✅ Scenario 3: Full Success Pipeline
- All stages PASS
- Deploy đồng thời 3 environments
- Slack success notification

## 📁 Cấu trúc Files

```
workshop2/
├── docker-compose.override.yml     # Jenkins + Docker CLI + Firebase CLI
├── setup.sh                       # Auto setup script
├── newbie_id_rsa                  # SSH private key
├── README.md                      # Documentation này
└── web-performance-project1-initial/
    ├── Jenkinsfile                 # Pipeline definition (3 parallel deploys)
    ├── firebase.json               # Firebase hosting config
    ├── .firebaserc                 # Project: khoand-workshop2
    ├── package.json                # npm scripts + dependencies
    ├── index.html                  # Main website
    ├── js/main.js                  # JavaScript với VAT logic
    ├── js/products.js              # Có lint warning (temp variable)
    └── js/main.test.js             # 20 unit tests cho main.js
```

## 🚀 Cấu trúc Deploy

### Remote Server Structure
```
/usr/share/nginx/html/jenkins/khoand2/
├── deploy/
│   ├── 20250913/          # Release 1
│   │   ├── index.html
│   │   ├── 404.html  
│   │   ├── css/
│   │   ├── js/
│   │   └── images/
│   ├── 20250914/          # Release 2
│   │   └── (same files)
│   ├── 20250915/          # Release 3
│   └── current -> 20250915  # Symlink to latest
```

### Container Structure (Same)
```
remote-host:/usr/share/nginx/html/jenkins/khoand2/deploy/
```

## 📊 Features Implemented

### ✅ Core CI/CD
- [x] **Automated Build** (npm install)
- [x] **Automated Testing** (ESLint + Jest)
- [x] **Multi-environment Deploy** (Firebase + Remote + Local)
- [x] **GitHub Webhook** (auto-trigger on push)
- [x] **Slack Integration** (success/failure notifications)

### ✅ Advanced Features
- [x] **Parallel Deployment** (3 environments simultaneously)
- [x] **Version Management** (YYYYMMDD releases)
- [x] **Rollback Support** (symlink current + keep 5 releases)
- [x] **Docker Integration** (Jenkins có thể gọi docker commands)
- [x] **SSH Deployment** (secure key-based authentication)

### ✅ DevOps Best Practices
- [x] **Infrastructure as Code** (Docker Compose)
- [x] **Pipeline as Code** (Jenkinsfile in repo)
- [x] **Automated Testing** (fail-fast approach)
- [x] **Multi-stage Deployment** (dev → staging → prod)
- [x] **Monitoring & Alerts** (Slack notifications)

## 🔧 Troubleshooting

### Docker Issues
```bash
# Nếu Jenkins không gọi được docker
docker exec jenkins docker ps  # Test docker access
# Fix: Đã mount /var/run/docker.sock + install docker.io
```

### Firebase Issues
```bash
# Nếu firebase command not found
docker exec jenkins firebase --version  # Should show 14.16.0
# Fix: Đã install trong Dockerfile với Node.js 20
```

### SSH Issues
```bash
# Test SSH manual
ssh -i workshop2/newbie_id_rsa newbie@118.69.34.46 -p 3334 "whoami"
# Should return: newbie
```

### Webhook Issues
```bash
# Check GitHub webhook delivery
# GitHub repo > Settings > Webhooks > Recent Deliveries
# Should see 200 OK responses
```

## 🌐 Kết quả URLs

### Production (Firebase)
- **URL**: https://khoand-workshop2.web.app
- **Console**: https://console.firebase.google.com/project/khoand-workshop2

### Staging (Remote Server) 
- **URL**: http://118.69.34.46/jenkins/khoand2/deploy/current/
- **SSH**: `ssh -i workshop2/newbie_id_rsa newbie@118.69.34.46 -p 3334`

### Development (Local Container)
```bash
# Check deployed files
docker exec remote-host ls -la /usr/share/nginx/html/jenkins/khoand2/deploy/current/
```

### Monitoring
- **Jenkins**: http://localhost:8080/job/workshop2-junior/
- **Slack**: #lnd-2025-workshop channel

## 📝 Demo Script

1. **Show pipeline running**: Jenkins console với 3 parallel stages
2. **Make lint error**: Uncomment temp variable → Push → FAIL
3. **Fix lint error**: Comment lại → Push → SUCCESS  
4. **Show 3 environments**: Firebase + Remote + Local deployed
5. **Show Slack notifications**: Success message với URLs
6. **Show version management**: Multiple releases + current symlink

---

## 🏆 Kết luận

Workshop 2 đã triển khai thành công một **production-ready CI/CD pipeline** với:
- ✅ **Automated testing** (lint + unit tests)
- ✅ **Multi-environment deployment** (3 parallel environments)
- ✅ **Zero-downtime deployment** (symlink strategy)
- ✅ **Monitoring & alerting** (Slack integration)
- ✅ **Infrastructure automation** (Docker + Jenkins)

Đây là foundation vững chắc cho **DevOps best practices** trong môi trường thực tế! 🚀 
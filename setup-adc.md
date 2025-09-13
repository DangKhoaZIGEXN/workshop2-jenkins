# Setup Application Default Credentials (ADC) cho Firebase

## 🔐 **Lợi ích của ADC so với Token Legacy:**

### ✅ **ADC (Recommended)**
- **Security**: Không cần hardcode token
- **Rotation**: Key có thể rotate dễ dàng
- **Permissions**: Fine-grained IAM permissions
- **Audit**: Đầy đủ audit logs trên Cloud Console
- **Future-proof**: Không bị deprecated

### ❌ **Token Legacy (Deprecated)**
- **Security risk**: Token dài hạn, khó rotate
- **Limited**: Ít control về permissions
- **Deprecated**: Sẽ bị remove trong future versions

## 🛠️ **Setup Steps:**

### BƯỚC 1: Tạo Service Account (Google Cloud Console)

1. **Truy cập**: https://console.cloud.google.com/
2. **Chọn project**: `khoand-workshop2`
3. **IAM & Admin** > **Service Accounts** > **Create Service Account**

```
Name: jenkins-ci-service-account
Description: Service account for Jenkins CI/CD deployment to Firebase
```

4. **Grant Roles**:
   - `Firebase Admin` (full Firebase access)
   - `Cloud Storage Admin` (cho hosting files)

5. **Create JSON Key**:
   - Click service account > **Keys** tab
   - **Add Key** > **Create new key** > **JSON**
   - Download: `khoand-workshop2-firebase-key.json`

### BƯỚC 2: Upload Key vào Jenkins

1. **Manage Jenkins** > **Credentials** > **Global**
2. **Add Credentials**:
   ```
   Kind: Secret file
   ID: firebase-service-account-key
   File: Upload khoand-workshop2-firebase-key.json
   Description: Firebase Service Account Key for ADC
   ```

### BƯỚC 3: Test ADC (Local)

```bash
# Download service account key vào workshop2/
# Test local deployment với ADC

cd workshop2/web-performance-project1-initial

# Set credentials
export GOOGLE_APPLICATION_CREDENTIALS="$PWD/../khoand-workshop2-firebase-key.json"

# Test deployment (should work without --token)
firebase deploy --only hosting --project=khoand-workshop2
```

### BƯỚC 4: Jenkinsfile đã được cập nhật

```groovy
withCredentials([file(credentialsId: 'firebase-service-account-key', variable: 'GOOGLE_APPLICATION_CREDENTIALS')]) {
    sh '''
        # Set environment variable for Application Default Credentials
        export GOOGLE_APPLICATION_CREDENTIALS=$GOOGLE_APPLICATION_CREDENTIALS
        
        # Deploy using ADC (no token needed)
        firebase deploy --only hosting --project=${PROJECT_NAME}
    '''
}
```

## 🔍 **Verify Setup:**

### ✅ **Jenkins Console sẽ show:**
```
=== DEPLOY TO FIREBASE ===
⚠  You are currently authenticated as a service account. For more information about service account authentication, see: https://firebase.google.com/docs/cli#service_account_authentication

=== Deploying to 'khoand-workshop2'...

i  deploying hosting
✔  Deploy complete!
```

### ✅ **Cloud Console Audit:**
- **Logging** > **Audit Logs**
- Sẽ thấy activities từ service account `jenkins-ci-service-account`

## 🔧 **Troubleshooting:**

### Issue: "Service account key not found"
```bash
# Check file exists in Jenkins
docker exec jenkins ls -la $GOOGLE_APPLICATION_CREDENTIALS
```

### Issue: "Permission denied"
```bash
# Check service account roles
# Google Cloud Console > IAM & Admin > IAM
# Verify jenkins-ci-service-account có đủ permissions
```

### Issue: "Project not found"
```bash
# Verify project name
firebase projects:list
```

## 🎯 **Migration Path:**

1. **Phase 1**: Setup ADC credentials (song song với token)
2. **Phase 2**: Test ADC deployment
3. **Phase 3**: Switch Jenkinsfile to ADC
4. **Phase 4**: Remove legacy token credential

Vậy là hoàn thành migration từ **legacy token** sang **secure ADC**! 🚀 
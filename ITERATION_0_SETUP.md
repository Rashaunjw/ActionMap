# Iteration 0 Setup Guide - Rashaun Branch

## ✅ Completed Steps

1. **Switched to rashaun branch** - All changes will be on this branch
2. **Created Heroku app**: `actionmap-infinitelooplegends`
   - App URL: https://actionmap-infinitelooplegends-f13c56ba3bab.herokuapp.com/
3. **Configured buildpacks** (in correct order):
   - heroku/nodejs (first)
   - heroku/ruby (second)
4. **Created PostgreSQL database**: `heroku-postgresql:essential-0`

## ⚠️ Pending Steps

### 1. Fix Ruby Version and Create Credentials

**Issue**: Ruby version mismatch (system has 3.4.6, project needs 3.3.8)

**Solution**:
```bash
# Make sure you're in the project directory
cd /Users/rashaunwilliams/CS457/FinalProject/agile-iterations-infinitelooplegends

# Use mise to set the correct Ruby version
mise use ruby@3.3.8

# Verify Ruby version
ruby -v  # Should show 3.3.8

# Install gems
bundle install

# Create credentials file
EDITOR='code --wait' bundle exec rails credentials:edit
```

**What to do in the credentials file**:
- The file will open with a basic `secret_key_base` already set
- **For now, just save and close** (we'll add API keys after Heroku deployment)
- This creates `config/credentials.yml.enc` and `config/master.key`

### 2. Push to Heroku

Once credentials are created:

```bash
# Make sure you're on rashaun branch
git checkout rashaun

# Commit credentials file (master.key is gitignored, which is correct)
git add config/credentials.yml.enc
git commit -m "Add Rails credentials file"
git push origin rashaun

# Push to Heroku
git push heroku rashaun:main
```

### 3. Set Up Database on Heroku

```bash
# Run database migrations and seed data
heroku run rails db:prepare --app actionmap-infinitelooplegends
```

### 4. Set RAILS_MASTER_KEY on Heroku

```bash
# This sets the master key from your local file to Heroku
heroku config:set RAILS_MASTER_KEY="$(< config/master.key)" --app actionmap-infinitelooplegends
```

### 5. Verify Heroku Deployment

Visit: https://actionmap-infinitelooplegends-f13c56ba3bab.herokuapp.com/

The app should load (though OAuth won't work yet until API keys are added).

## 📋 API Keys Configuration (Do After Heroku Deployment)

Once your Heroku app is deployed and accessible, you need to:

### Step 1: Get Your Heroku App URL
- Your app URL: `https://actionmap-infinitelooplegends-f13c56ba3bab.herokuapp.com`

### Step 2: Create Google OAuth App

1. Go to [Google Cloud Console](https://console.developers.google.com)
2. Create a new project (or select existing)
3. Enable "Google+ API" or "Google Identity API"
4. Go to **Credentials** → **Create Credentials** → **OAuth 2.0 Client ID**
5. Application type: **Web application**
6. **Authorized redirect URIs**: 
   ```
   https://actionmap-infinitelooplegends-f13c56ba3bab.herokuapp.com/auth/google_oauth2/callback
   ```
7. Copy the **Client ID** and **Client Secret**

### Step 3: Create GitHub OAuth App

1. Go to [GitHub Developer Settings](https://github.com/settings/developers)
2. Click **OAuth Apps** → **New OAuth App**
3. **Application name**: ActionMap (or your choice)
4. **Homepage URL**: `https://actionmap-infinitelooplegends-f13c56ba3bab.herokuapp.com`
5. **Authorization callback URL**: 
   ```
   https://actionmap-infinitelooplegends-f13c56ba3bab.herokuapp.com/auth/github/callback
   ```
6. Click **Register application**
7. Copy the **Client ID** and **Client Secret**

### Step 4: Get Geocodio API Key

1. Go to [Geocodio Dashboard](https://dash.geocod.io)
2. Sign up for a free account
3. Go to [API Keys page](https://dash.geocod.io/apikey)
4. Copy your API key

### Step 5: Add API Keys to Credentials

```bash
# Edit credentials file
EDITOR='code --wait' bundle exec rails credentials:edit
```

Add the following to your credentials file:

```yaml
secret_key_base: <already exists>

# OAuth Credentials
GOOGLE_CLIENT_ID: your-google-client-id-here
GOOGLE_CLIENT_SECRET: your-google-client-secret-here
GITHUB_CLIENT_ID: your-github-client-id-here
GITHUB_CLIENT_SECRET: your-github-client-secret-here

# API Keys
GEOCODIO_API_KEY: your-geocodio-api-key-here
```

**Important**: Replace the placeholder values with your actual keys!

### Step 6: Deploy Updated Credentials

```bash
# Commit the updated credentials
git add config/credentials.yml.enc
git commit -m "Add API keys to credentials"
git push origin rashaun

# Push to Heroku
git push heroku rashaun:main
```

### Step 7: Test OAuth

Visit your Heroku app and test:
- Google OAuth login
- GitHub OAuth login
- Representative search (uses Geocodio API)

## 🔧 GitHub Actions CI Setup

After credentials are set up:

1. **Add GitHub Secret**:
   - Go to your repo: https://github.com/sewanee-cs/agile-iterations-infinitelooplegends
   - Settings → Secrets and variables → Actions
   - Click **New repository secret**
   - Name: `RAILS_MASTER_KEY`
   - Value: Copy the contents of `config/master.key` (the entire file content)
   - Click **Add secret**

2. **Update GitHub Actions Workflow**:
   - Edit `.github/workflows/specs.yml`
   - Uncomment line 31:
     ```yaml
     RAILS_MASTER_KEY: ${{ secrets.RAILS_MASTER_KEY }}
     ```

3. **Commit and push**:
   ```bash
   git add .github/workflows/specs.yml
   git commit -m "Enable RAILS_MASTER_KEY in CI"
   git push origin rashaun
   ```

## 📝 Summary

**Current Status**:
- ✅ Heroku app created and configured
- ✅ Buildpacks set up correctly
- ✅ Database created
- ⏳ Credentials file needs to be created (blocked by Ruby version)
- ⏳ Code needs to be pushed to Heroku
- ⏳ API keys need to be added
- ⏳ CI needs to be configured

**Next Immediate Step**: Fix Ruby version and create credentials file (see Step 1 above).


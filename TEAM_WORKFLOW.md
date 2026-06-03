# Supabase Backend Workflow Guide

## 🔑 Keys to Remember

1. **NEVER commit** `lib/config/supabase_config.dart` with real credentials
2. **ALWAYS use** `.env` files for local development
3. **ALWAYS test** before pushing to production
4. **ALWAYS backup** your database before major changes

## 📝 Files to Add to .gitignore

Add these to your `.gitignore`:
```
# Supabase
.env
.env.local
.env.*.local

# Sensitive files
lib/config/supabase_config.dart

# IDE
.vscode/
.idea/

# Build
build/
.dart_tool/
*.iml
```

## 🚀 Development Workflow

### First Time Setup

```bash
# 1. Clone repository
git clone <repo-url>
cd tracktor_app

# 2. Copy environment template
cp .env.example .env

# 3. Edit .env with your Supabase credentials
nano .env  # or open in editor

# 4. Get dependencies
flutter pub get

# 5. Run app
flutter run
```

### Daily Development

```bash
# 1. Pull latest changes
git pull origin develop

# 2. Create feature branch
git checkout -b feature/your-feature-name

# 3. Make changes
# ... edit files ...

# 4. Test locally
flutter test
flutter run

# 5. Commit changes
git add .
git commit -m "feat: add new feature"

# 6. Push to branch
git push origin feature/your-feature-name

# 7. Create Pull Request
# ... on GitHub ...
```

## 🔄 Managing Database Migrations

### Creating New Migrations

1. Create a new SQL file in `supabase/migrations/`:
```bash
# Format: NNN_description.sql
# Example: supabase/migrations/002_add_ratings_table.sql
```

2. Write your migration:
```sql
-- Add new column
ALTER TABLE equipment ADD COLUMN rating DECIMAL(2,1) DEFAULT 0;

-- Or create new table
CREATE TABLE notifications (
  id BIGSERIAL PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES users(id),
  message TEXT NOT NULL,
  read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

3. Test locally in Supabase SQL Editor
4. Once verified, commit the migration file
5. Document in PR description

### Applying Migrations

In **Supabase Dashboard**:
1. Go to SQL Editor
2. Create new query
3. Copy migration file content
4. Run query
5. Verify changes

## 🏢 Team Collaboration

### Setting Up Supabase for Team

**Option 1: Shared Development Project** (Recommended for small teams)
- One Supabase project for all developers
- Each dev has access to dashboard
- Share credentials securely (use 1Password/LastPass)

**Option 2: Individual Projects**
- Each dev has own Supabase project
- Use `.env` for local overrides
- Better isolation, but harder to keep in sync

**Option 3: Separate Dev/Staging/Prod**
- Dev project for development
- Staging project for testing before production
- Production project for live app
- Different credentials for each

### Sharing Credentials Securely

❌ **DON'T do this**:
```
Email: slack message with credentials
Email: include credentials in commit
Email: attach .env file
```

✅ **DO this instead**:
```
1. Use password manager (1Password, LastPass, Bitwarden)
2. Share via secure link (LastPass shared folder)
3. Use GitHub Secrets for CI/CD
4. Use environment management tools (Vercel, etc.)
```

## 🧪 Testing Strategies

### Unit Tests

```dart
// test/services/supabase_service_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:tracktor_app/services/supabase_service.dart';

void main() {
  group('SupabaseService', () {
    test('Sign up creates new user', () async {
      final service = SupabaseService();
      
      final user = await service.signUp(
        email: 'test@example.com',
        password: 'testpass123',
        name: 'Test User',
        phone: '+1234567890',
        role: UserRole.farmer,
      );
      
      expect(user.email, 'test@example.com');
      expect(user.role, UserRole.farmer);
    });
  });
}
```

Run tests:
```bash
flutter test
```

### Integration Tests

```dart
// test_driver/app_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tracktor_app/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  
  group('End-to-end tests', () {
    testWidgets('Login flow', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();
      
      // Test login
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();
    });
  });
}
```

Run integration tests:
```bash
flutter test integration_test/app_test.dart
```

## 📊 Monitoring & Debugging

### View Supabase Logs

In **Supabase Dashboard**:
1. Go to **Logs** section
2. View database queries
3. Check authentication logs
4. Monitor API usage

### Debug API Calls

```dart
// Enable detailed logging
import 'dart:developer' as developer;

final response = await supabaseClient
    .from('equipment')
    .select()
    .then((data) {
      developer.log('Query result: $data');
      return data;
    });
```

### Common Issues

| Issue | Solution |
|-------|----------|
| 401 Unauthorized | Check auth token, sign in again |
| 403 Forbidden | Check RLS policies, verify ownership |
| 404 Not Found | Verify table/column names |
| Slow queries | Add indexes, optimize WHERE clauses |
| Connection timeout | Check internet, verify URL |

## 🚨 Backup & Recovery

### Daily Backups

Supabase automatically backs up daily. In **Supabase Dashboard**:
1. Go to **Backups** (project settings)
2. View automatic backups
3. Download if needed

### Manual Backup

```bash
# Export data
pg_dump postgres://<user>:<password>@<host>/postgres > backup.sql

# Or use Supabase CLI
supabase db dump --local > dump.sql
```

### Restore from Backup

In **Supabase Dashboard**:
1. Go to **Backups**
2. Click **Restore** on desired backup
3. Confirm (data will be replaced)
4. Wait for completion

## 🔒 Security Checklist

Before going live:

- [ ] Change all default passwords
- [ ] Enable Row Level Security on all tables
- [ ] Review RLS policies (check Supabase docs)
- [ ] Set up API rate limiting
- [ ] Enable email verification
- [ ] Configure SMTP for emails
- [ ] Use strong API keys
- [ ] Enable 2FA on Supabase account
- [ ] Review and restrict public access
- [ ] Set up database backups
- [ ] Configure SSL/TLS
- [ ] Review data retention policies
- [ ] Set up monitoring and alerts

## 🚀 Deployment to Production

### Pre-Deployment Checklist

1. Test thoroughly on staging
2. Review all database changes
3. Backup production database
4. Have rollback plan ready
5. Notify team members
6. Schedule off-peak time

### Database Changes

For schema changes in production:

```bash
# 1. Create migration
# supabase/migrations/XXX_change_name.sql

# 2. Test locally thoroughly

# 3. In Supabase Dashboard:
#    - Go to SQL Editor
#    - Run migration in dry run
#    - Review changes
#    - Execute migration
#    - Verify success

# 4. Deploy app with code changes
# 5. Monitor logs for issues
# 6. Keep rollback SQL ready
```

### Rollback Plan

Always have a rollback SQL ready:

```sql
-- Rollback: Remove new column
ALTER TABLE equipment DROP COLUMN rating;

-- Or: Recreate dropped data
INSERT INTO equipment_archive SELECT * FROM pg_dump;
```

## 📚 Documentation Requirements

When making backend changes:

1. **Create PR description** with:
   - What changed
   - Why it changed
   - Schema changes (if any)
   - Database migration queries
   - Testing steps
   - Rollback procedure

2. **Update relevant docs**:
   - SUPABASE_SETUP.md
   - MIGRATION_GUIDE.md
   - Code comments

3. **Add usage examples** in PR:
   ```dart
   // Example of new feature
   final result = await service.newFeature();
   ```

## 🔄 CI/CD Integration

### GitHub Actions Example

```yaml
name: Flutter Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    
    steps:
    - uses: actions/checkout@v2
    
    - name: Set up Flutter
      uses: subosito/flutter-action@v2
      
    - name: Get dependencies
      run: flutter pub get
      
    - name: Run tests
      run: flutter test
      
    - name: Build APK
      run: flutter build apk --release
```

### Environment Secrets

Set in GitHub repository settings:
```
SUPABASE_URL = https://xxx.supabase.co
SUPABASE_ANON_KEY = xxx
```

## 📞 Getting Help

1. **Supabase Issues**: Check [Supabase docs](https://supabase.com/docs)
2. **Team Questions**: Post in team Slack/Discord
3. **Bugs**: Create GitHub issue with:
   - Description
   - Steps to reproduce
   - Expected vs actual
   - Logs/screenshots
4. **Feature Requests**: Create discussion issue

## 📋 Quick Reference

```bash
# Install dependencies
flutter pub get

# Run app
flutter run

# Run tests
flutter test

# Build
flutter build apk
flutter build ios

# Check for issues
flutter analyze

# Format code
dart format lib/

# View logs
adb logcat | grep flutter
```

---

**Remember**: Always test locally before pushing. Always backup before making changes. Always communicate with the team!

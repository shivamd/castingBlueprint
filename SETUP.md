# Casting Blueprint - Setup Guide

## Prerequisites

- Ruby 3.2.2
- PostgreSQL 14+
- Redis (for Sidekiq background jobs)

## Local Development Setup

### 1. Install Dependencies

```bash
bundle install
```

### 2. Configure Credentials

Edit the Rails credentials file:

```bash
rails credentials:edit
```

Add the following structure:

```yaml
stripe:
  publishable_key: pk_test_...
  secret_key: sk_test_...
  webhook_secret: whsec_...

# For production only:
aws:
  access_key_id: YOUR_AWS_ACCESS_KEY
  secret_access_key: YOUR_AWS_SECRET_KEY
  region: us-east-1
  bucket: casting-blueprint-production
```

### 3. Database Setup

Make sure PostgreSQL is running:

```bash
brew services start postgresql@14
```

Create and migrate the database:

```bash
rails db:create
rails db:migrate
```

### 4. Create Admin User

Open Rails console and create an admin:

```bash
rails console
```

```ruby
AdminUser.create!(
  email: 'admin@castingblueprint.com',
  password: 'secure_password_here',
  password_confirmation: 'secure_password_here'
)
```

### 5. Start Services

In separate terminal windows:

```bash
# Rails server
rails server

# Sidekiq (background jobs)
bundle exec sidekiq

# Redis (if not already running)
redis-server
```

### 6. Stripe Webhook Setup (Local Testing)

Install Stripe CLI:

```bash
brew install stripe/stripe-cli/stripe
```

Forward webhooks to local server:

```bash
stripe listen --forward-to localhost:3000/webhooks/stripe
```

This will give you a webhook signing secret. Add it to your credentials.

## Testing the Flow

### 1. Visit Homepage

Navigate to `http://localhost:3000`

### 2. Test Checkout (Use Stripe Test Mode)

- Fill in customer name and email
- Use test card: `4242 4242 4242 4242`
- Expiry: Any future date
- CVC: Any 3 digits

### 3. Check Email (Letter Opener)

Emails will open in your browser automatically. Click the intake form link.

### 4. Submit Intake Form

Fill out the intake form and upload test files.

### 5. Admin Dashboard

- Navigate to `http://localhost:3000/admin`
- Login with your admin credentials
- View the order and intake form
- Upload a test Blueprint PDF
- Send delivery email

### 6. Access Blueprint

Click the link in the delivery email to view the Blueprint.

## Environment Variables

For production, set these environment variables:

```bash
ADMIN_EMAIL=admin@castingblueprint.com
RAILS_ENV=production
DATABASE_URL=postgresql://...
REDIS_URL=redis://...
```

## Production Deployment

### Heroku

```bash
heroku create casting-blueprint
heroku addons:create heroku-postgresql:mini
heroku addons:create heroku-redis:mini
heroku config:set ADMIN_EMAIL=admin@castingblueprint.com

# Set up credentials
EDITOR="code --wait" rails credentials:edit --environment production

git push heroku main
heroku run rails db:migrate
heroku run rails console
# Create admin user in console
```

### Configure S3 for Production

1. Create an S3 bucket
2. Create IAM user with S3 access
3. Add credentials to Rails credentials
4. Update `config/storage.yml` (already configured)
5. Set `RAILS_ENV=production`

### Set Up Stripe Webhooks

1. Go to Stripe Dashboard → Webhooks
2. Add endpoint: `https://yourdomain.com/webhooks/stripe`
3. Select event: `checkout.session.completed`
4. Copy webhook signing secret to credentials

## Troubleshooting

### PostgreSQL Connection Issues

If Rails can't connect to PostgreSQL:

```bash
# Check if PostgreSQL is running
brew services list

# Restart PostgreSQL
brew services restart postgresql@14

# Check config/database.yml has host: localhost
```

### Emails Not Sending (Development)

Make sure letter_opener is configured in `config/environments/development.rb`.
Emails should open automatically in your browser.

### Sidekiq Not Processing Jobs

Make sure Redis is running:

```bash
redis-cli ping
# Should return: PONG
```

Start Sidekiq:

```bash
bundle exec sidekiq
```

## Monitoring

- Check Sidekiq dashboard: `http://localhost:3000/sidekiq` (requires authentication)
- Check logs: `tail -f log/development.log`
- Check Stripe dashboard for payment events

## Security Notes

- Never commit `config/master.key` or `config/credentials.yml.enc` with real secrets
- Use strong passwords for admin accounts
- Enable 2FA on Stripe account
- Set up SSL/HTTPS in production
- Review and adjust rate limits in `config/initializers/rack_attack.rb`

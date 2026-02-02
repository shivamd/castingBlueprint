# Casting Blueprint

A Rails application for selling and delivering personalized acting career blueprints.

## Features

- **Stripe Checkout Integration** - Secure $199 payment processing
- **Magic Link Authentication** - No user accounts, secure token-based access
- **Intake Form** - Comprehensive actor information collection with file uploads
- **Admin Dashboard** - Manage orders, upload blueprints, trigger delivery
- **Email Notifications** - Automated emails for intake and delivery
- **Blueprint Delivery** - Secure PDF viewing and download

## Tech Stack

- Ruby 3.2.2
- Rails 7.0
- PostgreSQL
- Stripe for payments
- Active Storage + S3 for file storage
- Sidekiq for background jobs
- Devise for admin authentication

## Quick Start

See [SETUP.md](SETUP.md) for detailed setup instructions.

```bash
bundle install
rails db:create db:migrate
rails server
```

## User Flow

1. Customer purchases Blueprint via Stripe checkout ($199)
2. Webhook creates Order and sends intake form email with magic link
3. Customer fills intake form (expires in 7 days)
4. Admin receives notification and creates Blueprint PDF locally
5. Admin uploads Blueprint via dashboard
6. Admin triggers delivery email
7. Customer receives magic link to view/download Blueprint (permanent access)

## Admin Access

Navigate to `/admin` and login with admin credentials.

Create admin user:

```ruby
rails console
AdminUser.create!(email: 'admin@example.com', password: 'password', password_confirmation: 'password')
```

## Stripe Test Cards

- Success: `4242 4242 4242 4242`
- Decline: `4000 0000 0000 0002`

## License

Proprietary - All rights reserved

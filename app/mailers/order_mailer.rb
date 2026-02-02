class OrderMailer < ApplicationMailer
  default from: 'Casting Blueprint <hello@castingblueprint.com>'

  def intake_form_link(order)
    @order = order
    @intake_url = intake_form_url(token: order.signed_token)

    mail(
      to: order.email,
      subject: 'Complete Your Casting Blueprint Intake Form'
    )
  end

  def blueprint_delivery(order)
    @order = order
    @blueprint_url = blueprint_url(token: order.signed_token)

    mail(
      to: order.email,
      subject: 'Your Casting Blueprint is Ready!'
    )
  end
end

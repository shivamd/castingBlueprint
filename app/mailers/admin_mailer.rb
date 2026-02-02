class AdminMailer < ApplicationMailer
  default from: 'Casting Blueprint System <system@castingblueprint.com>',
          to: ENV.fetch('ADMIN_EMAIL', 'admin@castingblueprint.com')

  def new_intake_submitted(order)
    @order = order
    @intake_form = order.intake_form
    @admin_url = admin_order_url(order)

    mail(
      subject: "New Intake Submitted - #{order.customer_name}"
    )
  end
end

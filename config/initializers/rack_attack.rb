class Rack::Attack
  # Throttle login attempts
  throttle('admin_login/ip', limit: 5, period: 20.seconds) do |req|
    if req.path == '/admin_users/sign_in' && req.post?
      req.ip
    end
  end

  # Throttle checkout requests
  throttle('checkout/ip', limit: 3, period: 1.minute) do |req|
    if req.path == '/checkout' && req.post?
      req.ip
    end
  end

  # Throttle intake form submissions
  throttle('intake_form/ip', limit: 5, period: 1.hour) do |req|
    if req.path.start_with?('/intake/') && req.post?
      req.ip
    end
  end

  # Block requests from obviously bad IPs (you can add to this list)
  # blocklist('block_bad_ips') do |req|
  #   ['1.2.3.4', '5.6.7.8'].include?(req.ip)
  # end
end

# Enable rack-attack middleware
Rails.application.config.middleware.use Rack::Attack

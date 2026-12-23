class GuestsController < ApplicationController
  allow_unauthenticated_access
  rate_limit to: 10, within: 3.minutes, with: -> { redirect_to root_path, alert: "Try again later." }

  def create
    if authenticated?
      redirect_to root_path
    else
      guest = User.create_guest!
      start_new_session_for guest
      redirect_to mandala_path(guest.mandalas.sole)
    end
  end
end

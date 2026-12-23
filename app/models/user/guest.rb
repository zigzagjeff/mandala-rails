# A visitor trying the app before signing up: an ordinary user, born closed, so
# the incineration that deletes closed accounts deletes guests too.
#
# The `guest` boolean bends C4.4 (concepts as objects) on purpose. A guest has
# everything a user has, and a separate model would fork Current.user and every
# scope that hangs off it.
module User::Guest
  extend ActiveSupport::Concern

  class_methods do
    def create_guest!
      transaction do
        create!(guest: true, email_address: "guest-#{SecureRandom.hex(8)}@guest.invalid", password: SecureRandom.base58(24)).tap(&:close)
      end
    end
  end

  # The placeholder credentials are cleared first so a blank email address or
  # password fails validation instead of quietly keeping them.
  def claim(attributes)
    with_lock do
      self.email_address = self.password_digest = nil

      if update(attributes)
        update! guest: false
        reopen
        sessions.destroy_all
      end
    end
  end
end

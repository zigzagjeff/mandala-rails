module User::Onboarding
  extend ActiveSupport::Concern

  included do
    after_create :seed_first_mandala
  end

  private
    def seed_first_mandala
      if guest?
        Mandala::OnMyMindTemplate.seed_for(self)
      else
        Mandala::StartHereTemplate.seed_for(self)
      end
    end
end

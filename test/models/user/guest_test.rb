require "test_helper"

class User::GuestTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper

  setup { @guest = User.create_guest! }

  test "a guest starts with the filled-in mandala" do
    assert @guest.guest?
    assert_equal "On my mind", @guest.mandalas.sole.title
  end

  test "a guest is born closed, with deletion scheduled" do
    freeze_time do
      guest = nil

      assert_enqueued_with job: Users::IncinerationJob, at: User::Closeable::INCINERATED_AFTER.from_now do
        guest = User.create_guest!
      end

      assert guest.closed?
    end
  end

  test "incineration takes the guest and everything they made" do
    mandala = @guest.mandalas.sole
    grid_ids = mandala.grids.pluck(:id)

    travel User::Closeable::INCINERATED_AFTER + 1.day do
      Users::IncinerationJob.perform_now @guest
    end

    assert_not User.exists?(@guest.id)
    assert_not Mandala.exists?(mandala.id)
    assert_empty Grid.where(id: grid_ids)
    assert_empty Tile.where(grid_id: grid_ids)
  end

  test "claiming keeps the mandala and calls off the deletion" do
    mandala = @guest.mandalas.sole

    assert @guest.claim(email_address: "kept@example.com", password: "a-secure-passphrase")

    assert_not @guest.reload.guest?
    assert_not @guest.closed?
    assert_equal mandala, @guest.mandalas.sole
    assert_equal @guest, User.authenticate_by(email_address: "kept@example.com", password: "a-secure-passphrase")
  end

  test "claiming signs out every session the guest had" do
    @guest.sessions.create!
    @guest.claim(email_address: "kept@example.com", password: "a-secure-passphrase")

    assert_empty @guest.sessions.reload
  end

  test "claiming needs both an email address and a password" do
    [
      { email_address: "", password: "a-secure-passphrase" },
      { password: "a-secure-passphrase" },
      { email_address: "kept@example.com", password: "" },
      { email_address: "kept@example.com" }
    ].each do |attributes|
      assert_not @guest.claim(attributes), "claimed with #{attributes}"
      assert @guest.guest?
      assert @guest.reload.guest?
      assert @guest.closed?
    end
  end

  test "incineration spares a guest who signed up after the job loaded them" do
    travel User::Closeable::INCINERATED_AFTER + 1.day do
      stale = User.find(@guest.id)
      @guest.claim(email_address: "kept@example.com", password: "a-secure-passphrase")

      User::Incineration.new(stale).run
    end

    assert User.exists?(@guest.id)
  end
end

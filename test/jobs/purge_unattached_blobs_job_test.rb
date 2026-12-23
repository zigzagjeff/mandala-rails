require "test_helper"

class PurgeUnattachedBlobsJobTest < ActiveJob::TestCase
  setup { @blob = ActiveStorage::Blob.create_and_upload!(io: StringIO.new("note"), filename: "note.txt") }

  test "purges an old upload that was never saved" do
    travel PurgeUnattachedBlobsJob::PURGED_AFTER + 1.day do
      perform_enqueued_jobs { PurgeUnattachedBlobsJob.perform_later }
    end

    assert_not ActiveStorage::Blob.exists?(@blob.id)
    assert_not @blob.service.exist?(@blob.key)
  end

  test "keeps an old upload saved in a tile" do
    embed_in_tile

    travel PurgeUnattachedBlobsJob::PURGED_AFTER + 1.day do
      perform_enqueued_jobs { PurgeUnattachedBlobsJob.perform_later }
    end

    assert_kept
  end

  test "keeps a recent upload that may still be saved" do
    travel PurgeUnattachedBlobsJob::PURGED_AFTER - 1.day do
      perform_enqueued_jobs { PurgeUnattachedBlobsJob.perform_later }
    end

    assert_kept
  end

  test "keeps an upload saved between the sweep and its purge" do
    travel PurgeUnattachedBlobsJob::PURGED_AFTER + 1.day do
      assert_enqueued_with job: ActiveStorage::PurgeJob, args: [ @blob ] do
        PurgeUnattachedBlobsJob.perform_now
      end

      embed_in_tile
      perform_enqueued_jobs
    end

    assert_kept
  end

  test "runs on a schedule in production" do
    tasks = Rails.application.config_for(:recurring, env: "production")

    assert_equal PurgeUnattachedBlobsJob, tasks[:purge_unattached_blobs][:class].constantize
  end

  private
    def embed_in_tile
      tiles(:one).update! body: %(<action-text-attachment sgid="#{@blob.attachable_sgid}"></action-text-attachment>)
    end

    def assert_kept
      assert ActiveStorage::Blob.exists?(@blob.id)
      assert @blob.service.exist?(@blob.key)
    end
end

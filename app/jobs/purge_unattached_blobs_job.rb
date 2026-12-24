# Lexxy uploads a file as soon as it's dropped in the editor, but only saving the
# tile attaches it. The wait is long because saving a tile left open past it,
# or a draft the browser kept, would lose the image.
class PurgeUnattachedBlobsJob < ApplicationJob
  PURGED_AFTER = 14.days

  def perform
    ActiveStorage::Blob.unattached.where(created_at: ..PURGED_AFTER.ago).find_each(&:purge_later)
  end
end

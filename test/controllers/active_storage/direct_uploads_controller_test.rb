require "test_helper"

class ActiveStorage::DirectUploadsControllerTest < ActionDispatch::IntegrationTest
  test "create" do
    sign_in_as users(:one)

    assert_difference "ActiveStorage::Blob.count", 1 do
      post rails_direct_uploads_path, params: { blob: blob_params }, as: :json
    end

    assert_response :success
  end

  test "create accepts a guest" do
    post guest_path

    assert_difference "ActiveStorage::Blob.count", 1 do
      post rails_direct_uploads_path, params: { blob: blob_params }, as: :json
    end
  end

  test "create requires authentication" do
    assert_no_difference "ActiveStorage::Blob.count" do
      post rails_direct_uploads_path, params: { blob: blob_params }, as: :json
    end

    assert_redirected_to new_session_path
  end

  private
    def blob_params
      { filename: "note.txt", byte_size: 4, checksum: Digest::MD5.base64digest("note"), content_type: "text/plain" }
    end
end

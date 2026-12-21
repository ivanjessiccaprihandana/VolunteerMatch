require "test_helper"

class OrganizationProfileTest < ActiveSupport::TestCase
  def setup
    @user = User.create!(
      name: "Pengelola Organisasi",
      email: "organization-profile@example.com",
      password: "password123",
      password_confirmation: "password123",
      role: :organization
    )
  end

  test "requires an organization name" do
    profile = OrganizationProfile.new(user: @user)

    assert_not profile.valid?
    assert profile.errors.of_kind?(:organization_name, :blank)
  end

  test "is unverified by default" do
    profile = OrganizationProfile.create!(
      user: @user,
      organization_name: "Organisasi Test"
    )

    assert_not profile.verified?
  end

  test "renaming a verified organization needs a new verification" do
    profile = create_user(role: :organization).organization_profile
    assert profile.verified?

    profile.update!(city: "Bandung")
    assert profile.reload.verified?, "other edits keep the verification"

    profile.update!(organization_name: "Nama Lain")
    assert_not profile.reload.verified?
  end
end

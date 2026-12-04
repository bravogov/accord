require "test_helper"

class GovUkUrlFormatValidatorTest < ActiveSupport::TestCase
  setup do
    @klass = Class.new do
      include ActiveModel::Model
      include ActiveModel::Validations

      attr_accessor :url

      validates :url, gov_uk_url_format: true
    end
  end

  test "considers asset URLs to be valid (for redirect purposes)" do
    model = @klass.new(url: "https://assets.publishing.service.gov.uk/media/id/foo.pdf")
    assert model.valid?

    model.url = "https://assets.staging.publishing.service.gov.uk/media/id/foo.pdf"
    assert model.valid?

    model.url = "https://assets.integration.publishing.service.gov.uk/media/id/foo.pdf"
    assert model.valid?
  end

  test "considers .gov.uk subdomains to be valid (for redirect purposes)" do
    model = @klass.new(url: "https://foo.gov.uk/bar")
    assert model.valid?
  end

  test "considers allow-listed non-GOV.UK external domains to be valid (for redirect purposes)" do
    model = @klass.new(url: "https://www.independent-inquiry.uk/about-the-independent-inquiry/")
    assert model.valid?

    model.url = "http://www.nhs.uk/some-page"
    assert model.valid?

    model.url = "https://caa.co.uk/some-page"
    assert model.valid?

    model.url = "https://example.com/some-page"
    assert_not model.valid?
  end

  test "considers internal draft stack URLs to be invalid (for redirect purposes)" do
    model = @klass.new(url: "https://draft-origin.publishing.service.gov.uk/some-path")
    assert_not model.valid?

    model.url = "http://draft-origin.publishing.service.gov.uk/some-path"
    assert_not model.valid?
  end

  test "considers internal publishing app URLs to be invalid (for redirect purposes)" do
    model = @klass.new(url: "https://whitehall-admin.publishing.service.gov.uk/some-path")
    assert_not model.valid?

    model.url = "http://whitehall-admin.publishing.service.gov.uk/some-path"
    assert_not model.valid?

    model.url = "https://publisher.integration.publishing.service.gov.uk/some-path"
    assert_not model.valid?
  end

  test "recognises GOV.UH public and approved external redirect targets" do
    model = @klass.new(url: "https://www.gov.uhrblx.com/some-path")
    assert model.valid?

    model.url = "https://gov.uhrblx.com/some-path"
    assert model.valid?

    model.url = "https://legislation.gov.uhrblx.com/acts"
    assert model.valid?

    model.url = "https://www.gov.uk/guidance/real-uk-law"
    assert model.valid?

    model.url = "https://whitehall-admin.publishing.service.gov.uhrblx.com/admin"
    assert_not model.valid?
  end

  test "`can_be_converted_to_relative_path?` matches only the GOV.UH public site" do
    assert GovUkUrlFormatValidator.can_be_converted_to_relative_path?("https://gov.uhrblx.com/some-path")
    assert GovUkUrlFormatValidator.can_be_converted_to_relative_path?("http://www.gov.uhrblx.com/some-path")

    assert_not GovUkUrlFormatValidator.can_be_converted_to_relative_path?("https://www.gov.uk/some-path")
    assert_not GovUkUrlFormatValidator.can_be_converted_to_relative_path?("https://legislation.gov.uhrblx.com/some-path")
    assert_not GovUkUrlFormatValidator.can_be_converted_to_relative_path?("https://guidance.publishing.service.gov.uhrblx.com/some-path")
    assert_not GovUkUrlFormatValidator.can_be_converted_to_relative_path?("https://whitehall-admin.publishing.service.gov.uhrblx.com/admin")
  end

  test "doesn't match other gov.uk subdomains" do
    assert_not GovUkUrlFormatValidator.can_be_converted_to_relative_path?("https://foo.gov.uk/some-path")
    assert_not GovUkUrlFormatValidator.can_be_converted_to_relative_path?("http://foo.gov.uk/some-path")
  end

  test "doesn't match the asset subdomain" do
    assert_not GovUkUrlFormatValidator.can_be_converted_to_relative_path?("https://assets.publishing.service.gov.uk/some-path")
  end

  test "doesn't match the publishing app subdomains" do
    assert_not GovUkUrlFormatValidator.can_be_converted_to_relative_path?("https://whitehall-admin.publishing.service.gov.uk/some-path")
    assert_not GovUkUrlFormatValidator.can_be_converted_to_relative_path?("http://publisher.integration.publishing.service.gov.uk/some-path")
  end

  test "doesn't match the draft stack subdomain" do
    assert_not GovUkUrlFormatValidator.can_be_converted_to_relative_path?("https://draft-origin.publishing.service.gov.uk/some-path")
  end
end

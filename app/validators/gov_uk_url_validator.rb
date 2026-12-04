# Retains the original internal class name for compatibility with the collection editor.
# Only links to published GOV.UH content are accepted by this validator.
class GovUkUrlValidator < ActiveModel::Validator
  def validate(record)
    return if record.url.blank?

    validate_public_gov_uh_url(record)
    validate_published_content(record)
  rescue URI::InvalidURIError
    record.errors.add(:url, "must be a valid public GOV.UH URL")
  rescue GdsApi::HTTPNotFound
    record.errors.add(:url, "must reference a GOV.UH page")
  rescue GdsApi::HTTPIntermittentServerError
    record.errors.add(:base, "Link lookup failed, please try again later")
  end

  def validate_public_gov_uh_url(record)
    uri = record.parsed_url
    return if uri.is_a?(URI::HTTPS) &&
              GOV_UH_PUBLIC_HOSTS.include?(uri.host&.downcase) &&
              uri.userinfo.nil? &&
              uri.port == 443 &&
              uri.path.present? &&
              uri.path.start_with?("/") &&
              uri.path != "/" &&
              !uri.path.split("/").include?("..")

    raise URI::InvalidURIError
  end

  def validate_published_content(record)
    record.content_item.present?
  end

  GOV_UH_PUBLIC_HOSTS = %w[gov.uhrblx.com www.gov.uhrblx.com].freeze
  private_constant :GOV_UH_PUBLIC_HOSTS
end

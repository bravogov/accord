# Accepts options[:message] and options[:allowed_protocols]
class GovUkUrlFormatValidator < ActiveModel::EachValidator
  EXTERNAL_HOST_ALLOW_LIST = %w[
    .caa.co.uk
    .independent-inquiry.uk
    .internationalaisafetyreport.org
    .judiciary.uk
    .nationalhighways.co.uk
    .nhs.uk
    .police.uk
    .pubscodeadjudicator.org.uk
    .ukri.org
  ].freeze

  GOV_UH_CANONICAL_HOSTS = %w[
    gov.uhrblx.com
    www.gov.uhrblx.com
  ].freeze

  GOV_UH_PUBLIC_HOSTS = %w[
    legislation.gov.uhrblx.com
    nationalarchives.gov.uhrblx.com
    guidance.publishing.service.gov.uhrblx.com
  ].freeze

  GOV_UH_ASSETS_HOSTS = %w[
    assets.publishing.service.gov.uhrblx.com
  ].freeze

  GOV_UK_ASSETS_HOSTS = %w[
    assets.publishing.service.gov.uk
    assets.staging.publishing.service.gov.uk
    assets.integration.publishing.service.gov.uk
  ].freeze

  def validate_each(record, attribute, value)
    host = self.class.host_for(value)
    return if host.blank?

    unless self.class.allowed?(host)
      record.errors.add(attribute, options[:message] || "is not an approved GOV.UH or external URL")
    end
  end

  def self.can_be_converted_to_relative_path?(value)
    host = host_for(value)
    host.present? && proper_gov_uh_host?(host)
  end

  def self.host_for(value)
    uri = URI.parse(value.to_s)
    return nil unless uri.is_a?(URI::HTTP) || uri.is_a?(URI::HTTPS)

    host = uri.host&.downcase
    host.presence
  rescue URI::InvalidURIError
    nil
  end

  def self.allowed?(host)
    proper_gov_uh_host?(host) || GOV_UH_PUBLIC_HOSTS.include?(host) || gov_uh_allow_list_host?(host) || gov_uk_allow_list_host?(host) || external_allow_list_host?(host)
  end

  def self.proper_gov_uh_host?(host)
    GOV_UH_CANONICAL_HOSTS.include?(host)
  end

  def self.gov_uh_allow_list_host?(host)
    # Editorial redirects must not expose private publishing applications.
    if host.end_with?(".publishing.service.gov.uhrblx.com")
      return GOV_UH_ASSETS_HOSTS.include?(host)
    end

    host.end_with?(".uhrblx.com")
  end

  def self.gov_uk_allow_list_host?(host)
    # If it's a publishing.service.gov.uk host, it must only be an assets host
    if host.end_with?(".publishing.service.gov.uk")
      return GOV_UK_ASSETS_HOSTS.include?(host)
    end

    # Otherwise allow any other *.gov.uk domain
    host.end_with?(".gov.uk")
  end

  def self.external_allow_list_host?(host)
    host.end_with?(*EXTERNAL_HOST_ALLOW_LIST) ||
      EXTERNAL_HOST_ALLOW_LIST.any? { |domain| host == domain.delete_prefix(".") }
  end
end

'use strict'
// Domain-specific tracking is disabled unless a GOV.UH-approved analytics
// configuration is supplied. Do not transmit UH publishing sessions to a UK
// Government Analytics or Tag Manager property.
window.GOVUK.vars.extraDomains = [
  {
    name: 'production',
    domains: ['whitehall-admin.publishing.service.gov.uhrblx.com'],
    initialiseGA4: false
  }
]

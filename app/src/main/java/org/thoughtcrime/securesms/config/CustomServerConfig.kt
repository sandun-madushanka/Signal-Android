package org.thoughtcrime.securesms.config

// Configuration for custom server endpoints
object CustomServerConfig {
  const val CUSTOM_DOMAIN_SUFFIX: String = BuildConfig.CUSTOM_DOMAIN_SUFFIX

  val isCustomServerEnabled: Boolean
    get() = CUSTOM_DOMAIN_SUFFIX.isNotEmpty()

  fun transformUrl(originalUrl: String): String {
    if (!isCustomServerEnabled) {
      return originalUrl
    }

    if (originalUrl.startsWith("https://")) {
      val domain = originalUrl.substring(8)
      val pathStart = domain.indexOf('/')
      
      return if (pathStart != -1) {
        val domainPart = domain.substring(0, pathStart)
        val pathPart = domain.substring(pathStart)
        "https://$domainPart.$CUSTOM_DOMAIN_SUFFIX$pathPart"
      } else {
        "https://$domain.$CUSTOM_DOMAIN_SUFFIX"
      }
    }
    
    if (originalUrl.startsWith("http://")) {
      val domain = originalUrl.substring(7)
      val pathStart = domain.indexOf('/')
      
      return if (pathStart != -1) {
        val domainPart = domain.substring(0, pathStart)
        val pathPart = domain.substring(pathStart)
        "http://$domainPart.$CUSTOM_DOMAIN_SUFFIX$pathPart"
      } else {
        "http://$domain.$CUSTOM_DOMAIN_SUFFIX"
      }
    }
    
    val pathStart = originalUrl.indexOf('/')
    return if (pathStart != -1) {
      val domainPart = originalUrl.substring(0, pathStart)
      val pathPart = originalUrl.substring(pathStart)
      "$domainPart.$CUSTOM_DOMAIN_SUFFIX$pathPart"
    } else {
      "$originalUrl.$CUSTOM_DOMAIN_SUFFIX"
    }
  }

  fun transformHostname(hostname: String): String {
    if (!isCustomServerEnabled) {
      return hostname
    }
    return "$hostname.$CUSTOM_DOMAIN_SUFFIX"
  }
}

package com.d3vk0.wardriving.rf.village.mx.core.security

import okhttp3.CertificatePinner

/**
 * Pins SPKI SHA-256 para `*.rf-village-mx.com` (hojas + YE1/YE2 + ISRG X2).
 * Homologado con v2. Hoja rotada 2026-12-17; se conserva la hoja previa por solape.
 */
object TlsPins {
    const val DOMAIN = "rf-village-mx.com"

    val SPKI_SHA256_BASE64 = listOf(
        "qedxLGeNKjCxSDK6oj4VmvU8BNM6qtV2Ben4UxjoBQE=",
        "VUwGnQVqxR8x/NGJqYOufLnpjwBR3B6RCI2AsBduMXQ=",
        "s/tdAOmUzd8syaTuqfgGvFcn6DzA5Cmb+Vby1ST+U3Y=",
        "brzvtCELCIZUo4sD/qPX0ccRtPsd3DY6RfmxpOU9oB4=",
        "diGVwiVYbubAI3RW4hB9xU8e/CH2GnkuvVFZE8zmgzI=",
    )

    fun certificatePinner(): CertificatePinner {
        val pins = SPKI_SHA256_BASE64.map { "sha256/$it" }.toTypedArray()
        return CertificatePinner.Builder()
            .add(DOMAIN, *pins)
            .add("*.$DOMAIN", *pins)
            .build()
    }

    fun isPinnedHost(host: String): Boolean {
        val normalized = host.lowercase().trim()
        return normalized == DOMAIN || normalized.endsWith(".$DOMAIN")
    }
}

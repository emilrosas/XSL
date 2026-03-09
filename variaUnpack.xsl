<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="3.0" xmlns="http://www.tei-c.org/ns/1.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:tei="http://www.tei-c.org/ns/1.0"
    xmlns:HIS="http://www.example.org/ns/HIS"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:local="urn:local"
    exclude-result-prefixes="#all">
    
    <xsl:preserve-space elements="*"/>
    
    <xsl:output omit-xml-declaration="yes" indent="no"/>
    
    <xsl:mode on-no-match="shallow-skip"/>
    
    
    <xsl:template match="/">
        <xsl:for-each select="/tei:teiCorpus/tei:TEI">
            <xsl:result-document href="{@xml:id}.xml">
                <xsl:copy-of select="."/>
            </xsl:result-document>
        </xsl:for-each>
    </xsl:template>
    
    
</xsl:stylesheet>
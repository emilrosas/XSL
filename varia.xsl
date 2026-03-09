<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0" xmlns="http://www.tei-c.org/ns/1.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:tei="http://www.tei-c.org/ns/1.0"
    xmlns:HIS="http://www.example.org/ns/HIS"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:local="urn:local"
    exclude-result-prefixes="#all">
    
    <xsl:preserve-space elements="*"/>
    
    <xsl:output omit-xml-declaration="yes" indent="yes"/>
    
    
    
    <!-- Identity template -->
    <xsl:template match="node()|@*">
        <xsl:copy>
            <xsl:apply-templates select="node()|@*"/>
        </xsl:copy>
    </xsl:template>
    
    
    <xsl:template match="tei:p[@type='print' and count(@*) = 1]">
        <publisher>
            <xsl:apply-templates select="node()"/>
        </publisher>
    </xsl:template>
    
    <xsl:template match="tei:p[@type='dokpro' and count(@*) = 1]">
        <idno type='dokpro'>
            <xsl:apply-templates select="node()"/>
        </idno>
    </xsl:template>
    
    <xsl:template match="tei:facsimile[tei:graphic[not(@url) or normalize-space(@url)='']]">
        <xsl:copy>
            <xsl:apply-templates select="@*"/>
            <surface>
                <xsl:copy-of select="tei:graphic/@*[not(local-name() = 'url')]"/>
                <xsl:apply-templates select="tei:graphic/node()"/>
            </surface>
        </xsl:copy>
    </xsl:template>
    
    

    
</xsl:stylesheet>
<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0" xmlns="http://www.tei-c.org/ns/1.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:tei="http://www.tei-c.org/ns/1.0"
    xmlns:HIS="http://www.example.org/ns/HIS" exclude-result-prefixes="#all">
    
    <xsl:preserve-space elements="*"/>
    
    <xsl:output omit-xml-declaration="yes" indent="no"/>
    
    <!-- Identity template -->
    <xsl:template match="node()|@*">
        <xsl:copy>
            <xsl:apply-templates select="node()|@*"/>
        </xsl:copy>
    </xsl:template>
    
    
    
    <!-- Simplify @type attribute -->
    <xsl:template match="tei:ptr[@type]">
        <xsl:copy>
            
            <!-- Copy all attributes other than @type -->
            <xsl:copy-of select="@*[local-name() != 'type']"/>
            
            <!-- Rewrite @type to @type and @subtype -->
            <xsl:choose>
                <xsl:when test="contains(@type, '_')">
                    <xsl:attribute name="type" select="substring-before(@type, '_')"/>
                    <xsl:attribute name="subtype" select="substring-after(@type, '_')"/>
                </xsl:when>
                <xsl:otherwise>
                    <xsl:attribute name="type" select="@type"/>
                </xsl:otherwise>
            </xsl:choose>
            
            <xsl:apply-templates/>
        
        </xsl:copy>
    </xsl:template>
    
    <!--Change attribute from scribe to hand on non msdescription elements-->
    <xsl:template match="tei:fw/@scribe|tei:seg/@scribe|tei:del/@scribe|tei:delSpan/@scribe|tei:add/@scribe|tei:addSpan/@scribe|tei:div/@scribe|tei:retrace/@scribe|tei:text/@scribe|tei:p/@scribe">
        <xsl:attribute name="hand" select="."/>
    </xsl:template>
    
    <!--Concat value of subtype on app elements to comply with value rules-->
    <xsl:template match="tei:app[@subtype]">
        <xsl:copy>
            <xsl:copy-of select="@* except @subtype"/>
            <xsl:attribute name="subtype" select="replace(normalize-space(@subtype), '\s+', '_')"/>
            <xsl:apply-templates select="node()"/>
        </xsl:copy>
    </xsl:template>
    
    <!-- Correct @targets to @target -->
    <xsl:template match="tei:join/@targets">
        <xsl:attribute name="target">
            <xsl:value-of select="."/>
        </xsl:attribute>
    </xsl:template>
    
    <!-- Change @type to @unit on biblScope -->
    <xsl:template match="tei:biblScope/@type">
        <xsl:attribute name="unit">
            <xsl:value-of select="."/>
        </xsl:attribute>
    </xsl:template>
    
    
    <!-- Change custom verse attributes -->
    
    <xsl:template match="@realRhyme">
        <xsl:attribute name="rhyme" select="."/>
    </xsl:template>
    
    <xsl:template match="@realMet">
        <xsl:attribute name="met" select="."/>
    </xsl:template>
    
    <xsl:template match="@versetype">
        <xsl:attribute name="type" select="replace(normalize-space(.),  '\s+', '-')"/>
    </xsl:template>
    
    <xsl:template match="tei:ref/@hand|tei:ref/@scribe">
        <xsl:attribute name="resp" select="."/>
    </xsl:template>
    
    <!-- Se eget stilark for @an og @realAn -->
    

    
    
    
    <!-- FJERNES -->
    
    <!--Remove @type from teiHeader-->
    <xsl:template match="tei:teiHeader/@type"/>
    
    <!--Remove type attributes from variantEncoding-->
    <xsl:template match="tei:variantEncoding/@type"/>
    
    <!--Remove first attributes on line elements-->
    <xsl:template match="tei:l/@first"/>
    
    <!--Remove attributes from respStmt - they are represented as values of the element-->
    <xsl:template match="tei:respStmt/@type"/>
    
    <!--Remove @gathering from pb - represented in following fw element-->
    <xsl:template match="tei:pb/@gathering"/>
    
    <!-- Remove @var from rdg, used for internal markings only -->
    <xsl:template match="tei:rdg/@var"/>
    
    <!-- Remove @place='inline' from retrace – tag abuse -->
    <xsl:template match="tei:retrace[@place='inline']/@place"/>
    
    <!-- Rend attributes from book production – double check -->
    <xsl:template match="@rend['noIndent']|@rend['compareText']|@rend['colour']|@rend['free']|@rend['kreditering']|@rend['next']|@rend['nocolour']|@rend['noIndent']|@rend['noprint']|@rend['normal']|@rend['previous']|@rend['set']|@rend['simple']|@rend['sources']"/>
    
    
    
    <!-- Spekulative -->
    
    <xsl:template match="tei:roleName/@who">
        <xsl:attribute name="role" select="."/>
    </xsl:template>
    
    
    
    
</xsl:stylesheet>
<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:tei="http://www.tei-c.org/ns/1.0"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:local="urn:local"
    xmlns="http://www.tei-c.org/ns/1.0"
    exclude-result-prefixes="tei xs local">
    
    <xsl:output omit-xml-declaration="yes" indent="no"/>
    <xsl:preserve-space elements="*"/>
    
    <!-- Identity -->
    <xsl:template match="@*|node()">
        <xsl:copy>
            <xsl:apply-templates select="@*|node()"/>
        </xsl:copy>
    </xsl:template>
    
    <!-- Empty milestones we allow alongside the text-bearer -->
    <xsl:function name="local:isEmptyMilestone" as="xs:boolean">
        <xsl:param name="e" as="element()"/>
        <xsl:variable name="empty" select="empty($e/*) and not(exists($e/text()[normalize-space(.)!='']))"/>
        <xsl:sequence select="
            $empty and (
            $e/self::tei:lb or $e/self::tei:pb or $e/self::tei:cb
            or $e/self::tei:anchor or $e/self::tei:milestone
            )
            "/>
    </xsl:function>
    
    <!-- Helper: does element have any non-whitespace content (text OR non-empty child nodes)? -->
    <xsl:function name="local:hasNonWsContent" as="xs:boolean">
        <xsl:param name="e" as="element()"/>
        <xsl:sequence select="exists($e/node()[not(self::text()[normalize-space(.)=''])])"/>
    </xsl:function>
    
    <!-- The single element child that we can safely treat as the wrapper target -->
    <xsl:function name="local:textBearer" as="element()?">
        <xsl:param name="parent" as="element()"/>
        
        <xsl:variable name="candidates" select="$parent/*[not(local:isEmptyMilestone(.))]"/>
        
        <!-- strongest: has non-ws descendant text -->
        <xsl:variable name="tbText" select="$candidates[exists(.//text()[normalize-space(.)!=''])]"/>
        
        <!-- fallback: allow speaker/stage if it has any non-ws content (e.g. <hi>, <roleName>, etc.) -->
        <xsl:variable name="tbFallback"
            select="$candidates[self::tei:speaker or self::tei:stage][local:hasNonWsContent(.)]"/>
        
        <xsl:sequence select="
            if (count($tbText)=1) then $tbText[1]
            else if (count($tbText)=0 and count($tbFallback)=1 and count($candidates)=1) then $tbFallback[1]
            else ()
            "/>
    </xsl:function>
    
    <xsl:template
        match="tei:add[
        tei:note
        and count(*[not(self::tei:note)]) = 1
        and not(exists(text()[normalize-space(.) != '' and not(matches(., '^[\p{P}\s]+$'))]))
        ]"
        priority="60">
        
        <xsl:variable name="note" select="tei:note"/>
        <xsl:variable name="wrap" select="*[not(self::tei:note)][1]"/>
        
        <!-- 1) notes out first (preserve as-is) -->
        <xsl:apply-templates select="$note"/>
        
        <!-- 2) then the wrapper element, with <add> moved inside -->
        <xsl:element name="{local-name($wrap)}" namespace="http://www.tei-c.org/ns/1.0">
            <xsl:apply-templates select="$wrap/@*"/>
            <add>
                <xsl:apply-templates select="@*"/>
                <xsl:apply-templates select="$wrap/node()"/>
            </add>
        </xsl:element>
    </xsl:template>
    
    <!-- ADD: move into the single text-bearer when everything else is empty milestones -->
    <xsl:template match="tei:add[
        not(exists(text()[normalize-space(.)!='']))
        and exists(*)
        and local:textBearer(.)
        ]"
        priority="50">
        <xsl:variable name="wrap" select="local:textBearer(.)"/>
        <xsl:variable name="milestones" select="*[local:isEmptyMilestone(.)]"/>
        
        <xsl:choose>
            <!-- only proceed if all other element children are milestones -->
            <xsl:when test="count(*) = count($milestones) + 1">
                <xsl:element name="{local-name($wrap)}" namespace="http://www.tei-c.org/ns/1.0">
                    <xsl:apply-templates select="$wrap/@*"/>
                    <add>
                        <xsl:apply-templates select="@*"/>
                        <xsl:apply-templates select="$milestones"/>
                        <xsl:apply-templates select="$wrap/node()"/>
                    </add>
                </xsl:element>
            </xsl:when>
            <xsl:otherwise>
                <xsl:next-match/>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:template>
    
    <!-- DEL: same -->
    <xsl:template match="tei:del[
        not(exists(text()[normalize-space(.)!='']))
        and exists(*)
        and local:textBearer(.)
        ]"
        priority="50">
        <xsl:variable name="wrap" select="local:textBearer(.)"/>
        <xsl:variable name="milestones" select="*[local:isEmptyMilestone(.)]"/>
        
        <xsl:choose>
            <xsl:when test="count(*) = count($milestones) + 1">
                <xsl:element name="{local-name($wrap)}" namespace="http://www.tei-c.org/ns/1.0">
                    <xsl:apply-templates select="$wrap/@*"/>
                    <del>
                        <xsl:apply-templates select="@*"/>
                        <xsl:apply-templates select="$milestones"/>
                        <xsl:apply-templates select="$wrap/node()"/>
                    </del>
                </xsl:element>
            </xsl:when>
            <xsl:otherwise>
                <xsl:next-match/>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:template>
    
</xsl:stylesheet>
<xsl:stylesheet version="2.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:tei="http://www.tei-c.org/ns/1.0"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:local="urn:local-functions"
    xmlns="http://www.tei-c.org/ns/1.0"
    exclude-result-prefixes="#all">
    
    <xsl:output omit-xml-declaration="yes" indent="no"/>
    
    <!-- Identity -->
    <xsl:template match="@*|node()">
        <xsl:copy>
            <xsl:apply-templates select="@*|node()"/>
        </xsl:copy>
    </xsl:template>
    
    <!-- CASE: sp har flere <speaker> OG en <ptr> som ligger rett etter sp i en div -->
    <xsl:template
        match="tei:sp
        [count(tei:speaker) gt 1]
        [parent::tei:div]
        [(tei:l or tei:p)]
        [following-sibling::*[1][self::tei:ptr]]">
        
        <xsl:variable name="ptr" select="following-sibling::*[1][self::tei:ptr]"/>
        
        <xsl:copy>
            <xsl:apply-templates select="@*"/>
            
            <!-- A) merge speakers -->
            <speaker>
                <xsl:apply-templates
                    select="tei:speaker[1]/node()
                    | node()[preceding-sibling::tei:speaker][following-sibling::tei:speaker]
                    | tei:speaker[last()]/node()"
                    mode="merge"/>
            </speaker>
            
            <!-- resten av barna (uten speaker) -->
            <xsl:variable name="rest"
                select="node()[not(self::tei:speaker)
                and not(preceding-sibling::tei:speaker and following-sibling::tei:speaker)]"/>
            
            <!-- B) flytt ptr inn i siste l/p i resten -->
            <xsl:for-each select="$rest">
                <xsl:choose>
                    <xsl:when test="(self::tei:l or self::tei:p)
                        and . is ($rest[self::tei:l or self::tei:p])[last()]">
                        <xsl:copy>
                            <xsl:apply-templates select="@* | node()"/>
                            <xsl:copy-of select="$ptr"/>
                        </xsl:copy>
                    </xsl:when>
                    <xsl:otherwise>
                        <xsl:apply-templates select="."/>
                    </xsl:otherwise>
                </xsl:choose>
            </xsl:for-each>
            
        </xsl:copy>
    </xsl:template>
    
    <!-- Merge multiple consecutive speakers elements into one element
         (men IKKE når ptr-case gjelder – da håndteres det av templaten over) -->
    <xsl:template match="
        tei:sp[count(tei:speaker) &gt; 1]
        [not(parent::tei:div and (tei:l or tei:p)
        and following-sibling::*[1][self::tei:ptr])]">
        <xsl:copy>
            <xsl:apply-templates select="@*"/>
            
            <speaker>
                <xsl:apply-templates
                    select="tei:speaker[1]/node()
                    | node()[preceding-sibling::tei:speaker][following-sibling::tei:speaker]
                    | tei:speaker[last()]/node()"
                    mode="merge"/>
            </speaker>
            
            <xsl:apply-templates
                select="node()[not(self::tei:speaker)
                and not(preceding-sibling::tei:speaker and following-sibling::tei:speaker)]"/>
        </xsl:copy>
    </xsl:template>
    
    <xsl:template match="node() | @*" mode="merge">
        <xsl:copy>
            <xsl:apply-templates select="node() | @*" mode="merge"/>
        </xsl:copy>
    </xsl:template>
    
    <xsl:template match="tei:speaker" mode="merge">
        <xsl:apply-templates select="node()" mode="merge"/>
    </xsl:template>
    
    <!-- Move trailing punctuation into preceding element -->
    <xsl:template match="tei:speaker | tei:stage | tei:roleDesc">
        <xsl:variable name="trail"
            select="following-sibling::text()[1][matches(., '^[\s\p{P}\p{S}–—…]+$')]"/>
        <xsl:copy>
            <xsl:apply-templates select="node() | @*"/>
            <xsl:if test="$trail">
                <xsl:value-of select="replace($trail, '[&#x0D;&#x0A;&#x09;]+', '')"/>
            </xsl:if>
        </xsl:copy>
    </xsl:template>
    
    <!-- Suppress original trailing punctuation -->
    <xsl:template match="text()[preceding-sibling::*[1][self::tei:speaker or self::tei:stage or self::tei:roleDesc]
        and matches(., '^[\s]*[\p{P}\p{S}–—…]+[\s]*$')]"/>
    
    
    <!-- 1) Move ptr into preceding l/p/stage when they are siblings under div or sp -->
    <xsl:template match="
        (tei:l | tei:p | tei:stage)
        [parent::tei:div or parent::tei:sp]
        [following-sibling::*[1][self::tei:ptr]]">
        <xsl:copy>
            <xsl:apply-templates select="@* | node()"/>
            <!-- append the ptr that follows this element -->
            <xsl:copy-of select="following-sibling::*[1][self::tei:ptr]"/>
        </xsl:copy>
    </xsl:template>
    
    <!-- 2) Suppress original ptr that has l/p/stage as immediate preceding sibling under div or sp -->
    <xsl:template match="
        tei:ptr
        [parent::tei:div or parent::tei:sp]
        [preceding-sibling::*[1]
        [self::tei:l or self::tei:p or self::tei:stage]]"/>
    
    <!-- 3) For an <sp> in a <div> whose immediate following sibling is a <ptr>,
           move that ptr into the *last* l/p child of the sp
           (men IKKE når sp har multiple speakers – da håndteres det av kombinasjonstemplaten) -->
    <xsl:template match="
        tei:sp
        [parent::tei:div]
        [tei:l or tei:p]
        [following-sibling::*[1][self::tei:ptr]]
        [not(count(tei:speaker) gt 1)]">
        <!-- the ptr right after this sp -->
        <xsl:variable name="ptr" select="following-sibling::*[1][self::tei:ptr]"/>
        
        <xsl:copy>
            <xsl:apply-templates select="@*"/>
            
            <!-- walk over children; special handling for the last l/p only -->
            <xsl:for-each select="node()">
                <xsl:choose>
                    <!-- if this node IS the last l or p of this sp -->
                    <xsl:when test="
                        (self::tei:l or self::tei:p)
                        and generate-id()
                        = generate-id((../tei:l | ../tei:p)[last()])">
                        <xsl:copy>
                            <xsl:apply-templates select="@* | node()"/>
                            <!-- append the ptr from after the sp -->
                            <xsl:copy-of select="$ptr"/>
                        </xsl:copy>
                    </xsl:when>
                    <xsl:otherwise>
                        <xsl:apply-templates select="."/>
                    </xsl:otherwise>
                </xsl:choose>
            </xsl:for-each>
        </xsl:copy>
    </xsl:template>
    
    <!-- 4) Suppress the original ptr (child of div) whose immediate preceding sibling is an sp with l or p children -->
    <xsl:template match="
        tei:ptr
        [parent::tei:div]
        [preceding-sibling::*[1][self::tei:sp[tei:l or tei:p]]]"/>
    
    
    <!-- corr/lb -> lb -->
    <xsl:template match="tei:corr
        [count(node()[not(self::text()[normalize-space(.)=''])]) = 1]
        [count(tei:lb) = 1]">
        
        <xsl:variable name="lb" select="tei:lb[1]"/>
        
        <!-- switch context to the lb so xsl:copy copies <lb> -->
        <xsl:text>&#10;</xsl:text><!-- denne newlinen funegrer ikke -->
        <xsl:for-each select="$lb">
            <xsl:copy>
                <!-- 1) keep lb's own attributes -->
                <xsl:copy-of select="@*"/>
                
                <!-- 2) add corr's attributes that lb doesn't already have -->
                <xsl:for-each select="$lb/../@*">
                    <xsl:variable name="ln" select="local-name()"/>
                    <xsl:variable name="ns" select="namespace-uri()"/>
                    
                    <xsl:if test="not($lb/@*[local-name() = $ln and namespace-uri() = $ns])">
                        <xsl:copy-of select="."/>
                    </xsl:if>
                </xsl:for-each>
                
                <!-- lb is empty, but safe to keep -->
                <xsl:apply-templates select="node()"/>
            </xsl:copy>
        </xsl:for-each>
    </xsl:template>
    
</xsl:stylesheet>
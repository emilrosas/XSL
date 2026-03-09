<xsl:stylesheet version="2.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:tei="http://www.tei-c.org/ns/1.0"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:local="urn:local-functions"
    xmlns="http://www.tei-c.org/ns/1.0"
    exclude-result-prefixes="#all">
    
    <!-- Identity -->
    <xsl:template match="@*|node()">
        <xsl:copy>
            <xsl:apply-templates select="@*|node()"/>
        </xsl:copy>
    </xsl:template>
    
    <!-- Helper: normalise values so they can be used in xml:id and grouping -->
    <xsl:function name="local:norm-id" as="xs:string">
        <xsl:param name="val" as="xs:string"/>
        <!-- collapse whitespace and replace non-alnum with '_' -->
        <xsl:sequence select="
            replace(normalize-space($val), '[^A-Za-z0-9]+', '_')
            "/>
    </xsl:function>
    
    <!-- TEI root: insert standOff with anacrusis interps
         ONLY if there are any @an/@realAn on lg or l -->
    <xsl:template match="tei:TEI">
        <xsl:copy>
            <xsl:apply-templates select="@*"/>
            
            <!-- keep header -->
            <xsl:apply-templates select="tei:teiHeader"/>
            
            <!-- only add standOff if any @an/@realAn on lg or l -->
            <xsl:if test=".//tei:lg[@an or @realAn] or .//tei:l[@an or @realAn]">
                <xsl:text>&#10;</xsl:text>
                <standOff>
                    <xsl:text>&#10;</xsl:text>
                    <!-- intended / encoded anacrusis: only if any @an -->
                    <xsl:if test=".//tei:lg[@an] or .//tei:l[@an]">
                        <interpGrp xml:id="anacrusis"
                            type="anacrusis">
                            <xsl:text>&#10;</xsl:text>
                            <!-- group by NORMALISED value across lg + l -->
                            <xsl:for-each-group
                                select=".//tei:lg[@an] | .//tei:l[@an]"
                                group-by="local:norm-id(@an)">
                                <xsl:variable name="key"
                                    select="current-grouping-key()"/>
                                <!-- choose one representative original value for the label -->
                                <xsl:variable name="val"
                                    select="(current-group()/@an)[1]"/>
                                <interp xml:id="an-{$key}">
                                    <xsl:value-of select="$val"/>
                                </interp>
                                <xsl:text>&#10;</xsl:text>
                            </xsl:for-each-group>
                        </interpGrp>
                    </xsl:if>
                    
                    <!-- real (deviating) anacrusis: only if any @realAn -->
                    <xsl:if test=".//tei:lg[@realAn] or .//tei:l[@realAn]">
                        <xsl:text>&#10;</xsl:text>
                        <interpGrp xml:id="realAnacrusis"
                            type="anacrusis"
                            subtype="real">
                            <xsl:text>&#10;</xsl:text>
                            <xsl:for-each-group
                                select=".//tei:lg[@realAn] | .//tei:l[@realAn]"
                                group-by="local:norm-id(@realAn)">
                                <xsl:variable name="key"
                                    select="current-grouping-key()"/>
                                <xsl:variable name="val"
                                    select="(current-group()/@realAn)[1]"/>
                                <interp xml:id="realAn-{$key}">
                                    <xsl:value-of select="$val"/>
                                </interp>
                                <xsl:text>&#10;</xsl:text>
                            </xsl:for-each-group>
                        </interpGrp>
                    </xsl:if>
                    <xsl:text>&#10;</xsl:text>
                </standOff>
                <xsl:text>&#10;</xsl:text>
            </xsl:if>
            
            <!-- text comes after -->
            <xsl:apply-templates select="tei:text"/>
        </xsl:copy>
    </xsl:template>
    
    <!-- Rewrite @an / @realAn to @ana on BOTH lg and l -->
    <xsl:template match="tei:lg[@an or @realAn] | tei:l[@an or @realAn]">
        <!-- cache values -->
        <xsl:variable name="an"     select="@an"/>
        <xsl:variable name="realAn" select="@realAn"/>
        
        <!-- build NEW ana tokens for an / realAn -->
        <xsl:variable name="new-ana-tokens" as="xs:string*"
            select="(
            if ($an) then
            concat('#an-', local:norm-id($an))
            else (),
            if ($realAn) then
            concat('#realAn-', local:norm-id($realAn))
            else ()
            )"/>
        
        <!-- combine any existing @ana with new tokens -->
        <xsl:variable name="combined-ana" as="xs:string?">
            <xsl:sequence select="normalize-space(
                string-join((
                if (@ana) then string(@ana) else (),
                string-join($new-ana-tokens, ' ')
                ), ' ')
                )"/>
        </xsl:variable>
        
        <xsl:copy>
            <!-- copy all *other* attributes first -->
            <xsl:apply-templates
                select="@*[not(local-name() = ('an','realAn','ana'))]"/>
            
            <!-- (re)add ana if we have something -->
            <xsl:if test="$combined-ana != ''">
                <xsl:attribute name="ana" select="$combined-ana"/>
            </xsl:if>
            
            <!-- and now the children -->
            <xsl:apply-templates select="node()"/>
        </xsl:copy>
    </xsl:template>
    
</xsl:stylesheet>

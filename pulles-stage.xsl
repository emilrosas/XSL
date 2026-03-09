<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:tei="http://www.tei-c.org/ns/1.0"
    exclude-result-prefixes="tei">
    
    <!-- Default pass -->
    <xsl:mode on-no-match="shallow-copy"/>
    
    <!-- Separate mode for content we "move" into divs -->
    <xsl:mode name="moved" on-no-match="shallow-copy"/>
    
    <!-- 1) div: append (stage) or (lb+stage) if they immediately follow -->
    <xsl:template match="tei:div">
        <xsl:variable name="e1" select="following-sibling::*[1]"/>
        <xsl:variable name="e2" select="following-sibling::*[2]"/>
        
        <xsl:copy>
            <xsl:apply-templates select="@* | node()"/>
            
            <!-- Case A: div + stage -->
            <xsl:if test="$e1/self::tei:stage">
                <xsl:apply-templates select="$e1" mode="moved"/>
            </xsl:if>
            
            <!-- Case B: div + lb + stage -->
            <xsl:if test="$e1/self::tei:lb and $e2/self::tei:stage">
                <xsl:apply-templates select="$e1 | $e2" mode="moved"/>
            </xsl:if>
        </xsl:copy>
    </xsl:template>
    
    <!-- 2) Suppress ORIGINAL stage if it was moved (default mode only) -->
    
    <!-- stage immediately after div -->
    <xsl:template match="tei:stage[
        preceding-sibling::*[1][self::tei:div]
        ]"/>
    
    <!-- stage after lb after div -->
    <xsl:template match="tei:stage[
        preceding-sibling::*[1][self::tei:lb]
        and
        preceding-sibling::*[2][self::tei:div]
        ]"/>
    
    <!-- 3) Suppress ORIGINAL lb only when it's exactly between div and stage -->
    <xsl:template match="tei:lb[
        preceding-sibling::*[1][self::tei:div]
        and
        following-sibling::*[1][self::tei:stage]
        ]"/>
    
</xsl:stylesheet>
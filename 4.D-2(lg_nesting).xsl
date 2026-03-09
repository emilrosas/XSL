<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:math="http://www.w3.org/2005/xpath-functions/math"
    xmlns:tei="http://www.tei-c.org/ns/1.0"
    xmlns="http://www.tei-c.org/ns/1.0"
    exclude-result-prefixes="#all"
    version="3.0">
    
    <xsl:output method="xml" omit-xml-declaration="no" indent="no"/>
    
    <xsl:template match="node()|@*">
        <xsl:copy>
            <xsl:apply-templates select="node()|@*"/>
        </xsl:copy>
    </xsl:template>
    
    <!-- Assumes xmlns:tei="http://www.tei-c.org/ns/1.0" is declared on the stylesheet -->
    <!-- Assumes xmlns:tei="http://www.tei-c.org/ns/1.0" on the stylesheet -->
    <xsl:template match="tei:lg[tei:sp]">
        <xsl:variable name="first-sp" select="(tei:sp)[1]"/>
        <xsl:variable name="last-sp"  select="(tei:sp)[last()]"/>
        
        <!-- Leave behind anything before actual speech element -->
        <xsl:apply-templates select="$first-sp/preceding-sibling::node()"/>
        
        <!-- NEW: single-speech fast path (move original lg unchanged to wrap the line span) -->
        <xsl:choose>
            <xsl:when test="count(tei:sp) = 1">
                <xsl:variable name="sp"     select="tei:sp[1]"/>
                <xsl:variable name="firstL" select="$sp/tei:l[1]"/>
                <xsl:variable name="lastL"  select="$sp/tei:l[last()]"/>
                <xsl:text>&#10;</xsl:text>
                <sp>
                    <xsl:copy-of select="$sp/@*"/>
                    
                    <xsl:if test="$firstL">
                        <!-- pre-line material -->
                        <xsl:apply-templates select="$firstL/preceding-sibling::node()"/>
                        
                        <!-- span from first to last line -->
                        <xsl:variable name="span"
                            select="$firstL
                            | $firstL/following-sibling::node()
                            [count(.|$lastL/preceding-sibling::node())
                            = count($lastL/preceding-sibling::node())]
                            | $lastL"/>
                        
                        <!-- move the ORIGINAL lg (name + attributes) to wrap only the span -->
                        <xsl:copy>
                            <xsl:copy-of select="@*"/>
                            <xsl:apply-templates select="$span"/>
                        </xsl:copy>
                        
                        <!-- trailing material after last line -->
                        <xsl:apply-templates select="$lastL/following-sibling::node()"/>
                    </xsl:if>
                    
                    <!-- single speech but no lines: just copy its content -->
                    <xsl:if test="not($firstL)">
                        <xsl:apply-templates select="$sp/node()"/>
                    </xsl:if>
                </sp>
            </xsl:when>
            
            <!-- MULTI-SPEECH: original behavior -->
            <xsl:otherwise>
                <!-- Wrap first to last line per speech in a new lg -->
                <xsl:for-each select="tei:sp">
                    <xsl:variable name="pos"  select="position()"/>
                    <xsl:variable name="last" select="last()"/>
                    
                    <xsl:variable name="firstL" select="(tei:l)[1]"/>
                    <xsl:variable name="lastL"  select="tei:l[last()]"/>
                    
                    <xsl:variable name="span"
                        select="$firstL
                        | $firstL/following-sibling::node()
                        [count(.|$lastL/preceding-sibling::node())
                        = count($lastL/preceding-sibling::node())]
                        | $lastL"/>
                    
                    <xsl:text>&#10;</xsl:text><sp>
                        <xsl:copy-of select="@*"/>
                        
                        <xsl:if test="$firstL">
                            <xsl:apply-templates select="$firstL/preceding-sibling::node()"/>
                        </xsl:if>
                        
                        <xsl:if test="$firstL">
                            <lg>
                                <xsl:if test="$pos = 1">
                                    <xsl:copy-of select="../@*"/>
                                </xsl:if>
                                
                                <xsl:attribute name="part">
                                    <xsl:choose>
                                        <xsl:when test="$pos = 1">I</xsl:when>
                                        <xsl:when test="$pos = $last">F</xsl:when>
                                        <xsl:otherwise>M</xsl:otherwise>
                                    </xsl:choose>
                                </xsl:attribute>
                                
                                <xsl:apply-templates select="$span"/>
                            </lg>
                        </xsl:if>
                        
                        <!-- Leave trailing elements after final lg outside -->
                        <xsl:if test="$lastL">
                            <xsl:apply-templates select="$lastL/following-sibling::node()"/>
                        </xsl:if>
                        
                        <!-- Copy speeches without lines -->
                        <xsl:if test="not($firstL)">
                            <xsl:apply-templates select="node()"/>
                        </xsl:if>
                    </sp>
                </xsl:for-each>
            </xsl:otherwise>
        </xsl:choose>
        
        <xsl:apply-templates select="$last-sp/following-sibling::node()"/>
    </xsl:template>
    
    
    
    
</xsl:stylesheet>
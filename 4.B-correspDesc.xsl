<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0" xmlns="http://www.tei-c.org/ns/1.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:tei="http://www.tei-c.org/ns/1.0"
    xmlns:HIS="http://www.example.org/ns/HIS"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:local="urn:local"
    exclude-result-prefixes="#all">
    
    <xsl:preserve-space elements="*"/>
    
    <xsl:output omit-xml-declaration="yes" indent="no"/>
    
    
    
    <!-- Identity template -->
    <xsl:template match="node()|@*">
        <xsl:copy>
            <xsl:apply-templates select="node()|@*"/>
        </xsl:copy>
    </xsl:template>
    
    <xsl:template match="tei:p[@type = 'translation']">
        <xsl:apply-templates select="@*[name() != 'type']"/>
        <note type="{@type}">
            <p>
                <xsl:apply-templates select="node()"/>
            </p>
        </note>
    </xsl:template>
    
    <xsl:template match="tei:msDesc[.//HIS:letterinfo]">
        <xsl:copy>
            <xsl:apply-templates select="@*|node()"/>
            <!-- ingen note type="editorial" her -->
            <xsl:for-each select=".//HIS:letterinfo">
                <xsl:for-each select="HIS:translation[ancestor::tei:bibl]">
                    <note type="translation">
                        <p><xsl:apply-templates select="node()|@*"/></p>
                    </note>
                </xsl:for-each>
            </xsl:for-each>
        </xsl:copy>
    </xsl:template>
    
    <xsl:template match="tei:bibl[.//HIS:letterinfo]">
        <xsl:copy>
            <xsl:apply-templates select="@*|node()"/>
            
            <xsl:for-each select=".//HIS:letterinfo">
                <xsl:variable name="pd" select="tei:physDesc[1]"/>
                
                <xsl:if test="$pd">
                    <note type="editorial">
                        <xsl:choose>
                            <xsl:when test="$pd//tei:p">
                                <xsl:for-each select="$pd//tei:p">
                                    <p><xsl:apply-templates select="@*|node()"/></p>
                                </xsl:for-each>
                            </xsl:when>
                            <xsl:otherwise>
                                <p><xsl:value-of select="normalize-space($pd)"/></p>
                            </xsl:otherwise>
                        </xsl:choose>
                    </note>
                </xsl:if>
                
                <xsl:for-each select="HIS:translation">
                    <note type="translation">
                        <p><xsl:apply-templates select="@*|node()"/></p>
                    </note>
                </xsl:for-each>
            </xsl:for-each>
        </xsl:copy>
    </xsl:template>
    
    <xsl:template match="tei:profileDesc">
        <xsl:copy>
            <xsl:apply-templates select="@*"/>
            <xsl:for-each select="ancestor::tei:TEI[1]//HIS:letterinfo"><xsl:text>&#10;</xsl:text>
                <xsl:variable name="sender" select="tei:name[@role='sender']"/>
                <xsl:variable name="recipient" select="tei:name[@role='recipient']"/>
                <xsl:variable name="date" select="tei:date|tei:origDate"/>
                <xsl:variable name="place" select="tei:origPlace|tei:placeName"/>
                
                <correspDesc>
                    <xsl:copy-of select="@corresp"/>
                    <xsl:text>&#10;</xsl:text>
                    <correspAction type="sent">
                        <xsl:text>&#10;</xsl:text>
                        <xsl:for-each select="$sender">
                            <persName>
                                <xsl:apply-templates select="node()"/>
                            </persName>
                            <xsl:text>&#10;</xsl:text>
                        </xsl:for-each>
                        <xsl:if test="$place">
                            <placeName>
                                <xsl:apply-templates select="$place/node()"/>
                            </placeName>
                            <xsl:text>&#10;</xsl:text>
                        </xsl:if>
                        <xsl:if test="$date">
                            <date>
                                <xsl:apply-templates select="$date/@*|$date/node()"/>
                            </date>
                            <xsl:text>&#10;</xsl:text>
                        </xsl:if>
                    </correspAction>
                    <xsl:text>&#10;</xsl:text>
                    <correspAction type="received">
                        <xsl:text>&#10;</xsl:text>
                        <persName>
                            <xsl:text>&#10;</xsl:text>
                            <xsl:apply-templates select="$recipient/node()"/>
                        </persName>
                        <xsl:text>&#10;</xsl:text>
                    </correspAction>
                    <xsl:text>&#10;</xsl:text>
                </correspDesc>
            </xsl:for-each>
            <xsl:apply-templates select="node()"/>
            
        </xsl:copy>
    </xsl:template>
    
    <xsl:template match="HIS:letterinfo[(parent::tei:msDesc or parent::HIS:hisMsDesc) and not(ancestor::tei:bibl)]">
        <xsl:apply-templates select="tei:physDesc"/>
        
        
        <xsl:if test="HIS:translation">
            <additional>
                <xsl:for-each select="HIS:translation">
                    <p><note type="translation"><xsl:apply-templates select="@*|node()"/></note></p>
                </xsl:for-each>
            </additional>
        </xsl:if>
    </xsl:template>
    
    <xsl:template match="HIS:letterinfo"/>
    
    
    <!--Change envelope element to div/opener-->
    <xsl:template match="HIS:envelope">
        <div>
            <xsl:copy-of select="@type"/>
            <opener>
                <xsl:apply-templates select="node()[not(self::tei:div[@type='envelope_note'])]"/>
            </opener>
        </div>
        <xsl:copy-of select="tei:div[@type='envelope_note']"/>
    </xsl:template>
    
    <!--Wrap add elements that are direct children of div in a p element-->
    <xsl:template match="tei:div/HIS:hisAdd">
        <p>
            <add>
                <xsl:apply-templates select="node()|@*"/>
            </add>
        </p>
    </xsl:template>
    
    <!--Change bibl elements within gloss elements to ref for quotes and references-->
    <xsl:template match="tei:bibl[ancestor::HIS:hisGloss or ancestor::tei:gloss]">
        <ref>
            <xsl:apply-templates select="node() | @*"/>
        </ref>
    </xsl:template>
    
</xsl:stylesheet>
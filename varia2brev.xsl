<xsl:stylesheet version="2.0"
    xmlns="http://www.tei-c.org/ns/1.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:tei="http://www.tei-c.org/ns/1.0"
    xmlns:HIS="http://example.org/ns/HIS"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:local="urn:local"
    exclude-result-prefixes="#all">
    
    <xsl:preserve-space elements="*"/>
    
    <xsl:output omit-xml-declaration="yes" indent="yes"/>
    <!-- IMPORTANT: don't strip whitespace globally -->
    <!-- <xsl:strip-space elements="*"/> -->
    
    <!-- Identity -->
    <xsl:template match="@*|node()">
        <xsl:copy>
            <xsl:apply-templates select="@*|node()"/>
        </xsl:copy>
    </xsl:template>
    
    <!-- Replace teiCorpus with a single TEI -->
    <xsl:template match="tei:teiCorpus">
        <TEI>
            <xsl:copy-of select="@xml:id"/>
            
            <xsl:call-template name="make-merged-header"/>
            
            <!-- TEI wants text->group->text (this is how you get text/text/text legally) -->
            <text>
                <group>
                    <!-- Process each child tei:text through templates -->
                    <xsl:apply-templates select="tei:TEI/tei:text" mode="wrap-text"/>
                </group>
            </text>
        </TEI>
    </xsl:template>
    
    <!-- Wrap each child tei:text as a group member text, but KEEP ALL its content -->
    <xsl:template match="tei:text" mode="wrap-text">
        <text xmlns="http://www.tei-c.org/ns/1.0">
            
            <!-- Make corresp from parent TEI/@xml:id -->
            <xsl:if test="../@xml:id">
                <xsl:attribute name="corresp" select="concat('#', ../@xml:id)"/>
                <!-- if you do NOT want the #, use: select="../@xml:id" -->
            </xsl:if>
            
            <!-- Optionally inherit OTHER parent TEI attributes, but skip xml:id -->
            <xsl:for-each select="../@*[not(node-name(.) = QName('http://www.w3.org/XML/1998/namespace','id'))]">
                <xsl:variable name="aname" select="node-name(.)"/>
                <xsl:if test="not(@*[node-name(.) = $aname])">
                    <xsl:copy/>
                </xsl:if>
            </xsl:for-each>
            
            <!-- Copy the tei:text attrs and content -->
            <xsl:apply-templates select="@*|node()"/>
        </text>
    </xsl:template>
    
    
    
    <!-- Build merged header:
       - start from teiCorpus/teiHeader
       - rebuild fileDesc/sourceDesc with merged msDesc + bibl
  -->
    <xsl:template name="make-merged-header">
        <xsl:variable name="ch" select="tei:teiHeader"/>
        
        <teiHeader>
            <!-- Copy everything except fileDesc (we rebuild it to control sourceDesc) -->
            <xsl:copy-of select="$ch/*[not(self::tei:fileDesc)]"/>
            
            <xsl:choose>
                <xsl:when test="$ch/tei:fileDesc">
                    <xsl:apply-templates select="$ch/tei:fileDesc" mode="rebuild-fileDesc"/>
                </xsl:when>
                <xsl:otherwise>
                    <fileDesc>
                        <titleStmt><title>Merged from teiCorpus</title></titleStmt>
                        <publicationStmt><p>Generated automatically from teiCorpus.</p></publicationStmt>
                        <sourceDesc>
                            <xsl:call-template name="emit-merged-sourceDesc"/>
                        </sourceDesc>
                    </fileDesc>
                </xsl:otherwise>
            </xsl:choose>
        </teiHeader>
    </xsl:template>
    
    <!-- Rebuild fileDesc: copy everything but replace sourceDesc -->
    <xsl:template match="tei:fileDesc" mode="rebuild-fileDesc">
        <fileDesc>
            <xsl:copy-of select="@*"/>
            <xsl:copy-of select="node()[not(self::tei:sourceDesc)]"/>
            <sourceDesc>
                <xsl:call-template name="emit-merged-sourceDesc"/>
            </sourceDesc>
        </fileDesc>
    </xsl:template>
    
    <!-- Aggregate msDesc + bibl from all child TEI headers -->
    <xsl:template name="emit-merged-sourceDesc">
        <xsl:variable name="ms" select="root(.)//tei:TEI/tei:teiHeader//tei:msDesc"/>
        <xsl:variable name="bb" select="root(.)//tei:TEI/tei:teiHeader//tei:bibl"/>
        
        <p>sourceDesc merged from child TEI headers.</p>
        
        <xsl:if test="exists($ms)">
            <list>
                <head>msDesc (merged)</head>
                <xsl:for-each select="$ms">
                    <item>
                        <msDesc xmlns="http://www.tei-c.org/ns/1.0">
                            
                            <!-- 1) inherit attributes from the parent TEI of the ORIGINAL msDesc -->
                            <xsl:for-each select="ancestor::tei:TEI[1]/@*">
                                <xsl:variable name="aname" select="node-name(.)"/>
                                <!-- only copy if msDesc doesn't already have that attribute -->
                                <xsl:if test="not(current()/@*[node-name(.) = $aname])">
                                    <xsl:copy/>
                                </xsl:if>
                            </xsl:for-each>
                            
                            <!-- 2) keep msDesc's own attributes (these override inherited ones) -->
                            <xsl:apply-templates select="@*"/>
                            
                            <!-- 3) keep all children of msDesc -->
                            <xsl:apply-templates select="node()"/>
                            
                        </msDesc>
                    </item>
                </xsl:for-each>
                
            </list>
        </xsl:if>
        
        <xsl:if test="exists($bb)">
            <listBibl>
                <head>bibl (merged)</head>
                <xsl:for-each select="$bb">
                    <bibl xmlns="http://www.tei-c.org/ns/1.0">
                        <xsl:for-each select="ancestor::tei:TEI[1]/@*">
                            <xsl:variable name="aname" select="node-name(.)"/>
                            <xsl:if test="not(current()/@*[node-name(.) = $aname])">
                                <xsl:copy/>
                            </xsl:if>
                        </xsl:for-each>
                        <xsl:apply-templates select="@*|node()"/>
                    </bibl>
                </xsl:for-each>
                
            </listBibl>
        </xsl:if>
    </xsl:template>
    
</xsl:stylesheet>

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
    
    <xsl:variable name="source-uri" select="base-uri(/)"/>
    <xsl:variable name="source-name" select="tokenize($source-uri, '/')[last()]"/>
    
    <xsl:variable name="suffix" select="substring($source-name, string-length($source-name) - 5)"/>
    
    <xsl:template match="/">
        
        <xsl:variable name="origHeader" select="//tei:teiHeader[1]"/>
        <xsl:variable name="titleStmt" select="$origHeader/tei:fileDesc/tei:titleStmt"/>
        <xsl:variable name="editionStmt" select="$origHeader/tei:fileDesc/tei:editionStmt"/>
        <xsl:variable name="publicationStmt" select="$origHeader/tei:fileDesc/tei:publicationStmt"/>
        <xsl:variable name="encodingDesc" select="$origHeader/tei:encodingDesc"/>
        
        <xsl:for-each select="//tei:group/tei:text">
            
            <xsl:variable name="correspRaw" select="@corresp"/>
            <xsl:variable name="correspID" select="replace($correspRaw, '^#', '')"/>
            
            <xsl:variable name="filename" select="concat($correspID, $suffix)"/>
            
            <xsl:result-document href="{$filename}" method="xml" indent="yes">
                
                <TEI xmlns="http://www.tei-c.org/ns/1.0">
                   
                    <teiHeader>
                        
                        <fileDesc>
                           
                            <xsl:copy-of select="$titleStmt"/>
                            <xsl:copy-of select="$editionStmt"/>
                            <xsl:copy-of select="$publicationStmt"/>
                            
                            <sourceDesc>
                                <xsl:copy-of select="//tei:msDesc[@xml:id = $correspID]"/>
                                <xsl:copy-of select="//tei:bibl[@xml:id = $correspID]"/>
                            </sourceDesc>
                        
                        </fileDesc>
                        
                        <xsl:copy-of select="$encodingDesc"/>
                        
                        <profileDesc>
                            <xsl:copy-of select="//tei:correspDesc[@corresp = concat('#', $correspID) or @corresp = $correspID]"/>
                        </profileDesc>
                        
                    </teiHeader>
                    
                    <xsl:copy-of select="."/>
                
                </TEI>
                
            </xsl:result-document>
            
        </xsl:for-each>
        
    </xsl:template>
    
</xsl:stylesheet>
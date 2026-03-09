<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0" xmlns="http://www.tei-c.org/ns/1.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:tei="http://www.tei-c.org/ns/1.0"
    xmlns:HIS="http://www.example.org/ns/HIS"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:local="urn:local"
    exclude-result-prefixes="#all">
    
    <!--<xsl:preserve-space elements="*"/>-->
    
    <xsl:strip-space elements="*"/>
    
    <xsl:output omit-xml-declaration="yes" indent="yes"/>
    
    
    
    <!-- Identity template -->
    <xsl:template match="node()|@*">
        <xsl:copy>
            <xsl:apply-templates select="node()|@*"/>
        </xsl:copy>
    </xsl:template>
    
    <!-- Change namespace for common elements, copy all attributes and child elements -->
    <xsl:template match="HIS:hisSp">
        <sp>
            <xsl:apply-templates select="node()|@*"/>
        </sp>
    </xsl:template>
    
    <xsl:template match="HIS:hisRef">
        <ref>
            <xsl:apply-templates select="node()|@*"/>
        </ref>
    </xsl:template>
    
    <xsl:template match="HIS:hisAdd">
        <add>
            <xsl:apply-templates select="node()|@*"/>
        </add>
    </xsl:template>
    
    <xsl:template match="HIS:hisAdd[HIS:hisSp or HIS:hisDiv or count(.//*) > 2]">
        <xsl:variable name="id" select="concat('addSpan-', generate-id())"/>
        <addSpan spanTo="#{$id}-end">
            <xsl:copy-of select="@*"/>
        </addSpan>
        <xsl:apply-templates select="node()"/>
        <anchor xml:id="{$id}-end"/>
    </xsl:template>
    
    <xsl:template match="HIS:hisDel">
        <del>
            <xsl:apply-templates select="node()|@*"/>
        </del>
    </xsl:template>
    
    <xsl:template match="HIS:hisDel[HIS:hisSp or HIS:hisDiv or count(.//*) > 2]">  
        <xsl:variable name="id" select="concat('delSpan-', generate-id())"/>
        <delSpan spanTo="#{$id}-end">
            <xsl:copy-of select="@*"/>
        </delSpan>
        <xsl:apply-templates select="node()"/>
        <anchor xml:id="{$id}-end"/>
    </xsl:template>
    
    <xsl:template match="HIS:hisMsDesc">
        <msDesc>
            <xsl:apply-templates select="node()|@*"/>
        </msDesc>
    </xsl:template>
    
    <xsl:template match="HIS:hisCastGroup">
        <castGroup>
            <xsl:apply-templates select="node()|@*"/>
        </castGroup>
    </xsl:template>
    
    <xsl:template match="HIS:hisNote">
        <note>
            <xsl:apply-templates select="node()|@*"/>
        </note>
    </xsl:template>
    
    <xsl:template match="HIS:hisCastList">
        <castList>
            <xsl:apply-templates select="node()|@*"/>
        </castList>
    </xsl:template>
    
    <xsl:template match="HIS:hisDocImprint">
        <docImprint>
            <xsl:apply-templates select="node()|@*"/>
        </docImprint>
    </xsl:template>
    
    <xsl:template match="HIS:hisGloss">
        <gloss>
            <xsl:apply-templates select="node()|@*"/>
        </gloss>
    </xsl:template>
    
    <xsl:template match="HIS:hisTerm">
        <term>
            <xsl:apply-templates select="node()|@*"/>
        </term>
    </xsl:template>
    
    <xsl:template match="HIS:hisStage">
        <stage>
            <xsl:apply-templates select="node()|@*"/>
        </stage>
    </xsl:template>
    
    <xsl:template match="HIS:hisDiv">
        <div>
            <xsl:apply-templates select="node()|@*"/>
        </div>
    </xsl:template>
    
    <xsl:template match="HIS:synopticViewPtr">
        <ptr>
            <xsl:apply-templates select="node()|@*"/>
        </ptr>
    </xsl:template>
    
    <xsl:template match="HIS:hisLg">
        <lg>
            <xsl:apply-templates select="node()|@*"/>
        </lg>
    </xsl:template>
    
    
    
    <!-- Changes clarification to retrace or add, depending on context -->
    <xsl:template match="HIS:clarification[@place='inline' or not(@place)]">
        <retrace>
            <xsl:apply-templates select="node()|@*"/>
        </retrace>
    </xsl:template>
    
    <xsl:template match="HIS:clarification[@place='offline']">
        <add>
            <xsl:apply-templates select="node()|@*"/>
        </add>
    </xsl:template>
    
    
    <!-- Change diacrit element to <> -->
    <xsl:template match="HIS:diacrit[@type = 'left']">&lt;</xsl:template>
    <xsl:template match="HIS:diacrit[@type = 'right']">&gt;</xsl:template>
    
    
    <!--Replaces <HIS:printer> with a <publisher><orgName type="printer"> ?-->
    <xsl:template match="HIS:printer">
        <publisher>
            <orgName type="printer">
                <xsl:apply-templates/>
            </orgName>
        </publisher>
    </xsl:template>
    
    
    <!-- NB NB NB NB NB NB NB -->
    <!-- Make sure that this is not needed before transformation -->
    <!-- Remove @var attributes on variantEncoding, just used for internal markings -->
    <xsl:template match="HIS:hisRdg">
        <rdg>
            <xsl:apply-templates select="node()|@*"/>
        </rdg>
    </xsl:template>
    
    
    <!-- Removes HIS:spOpener entirely, but keeps children -->
    <xsl:template match="HIS:spOpener">
        <xsl:apply-templates select="node()"/>
    </xsl:template>
    
    <!-- Remove lg elements only for book production -->
    <xsl:template match="HIS:hisLg[(@rend = ('opAlign', 'poem')) and count(@*) = 1]">
        <xsl:apply-templates select="node()"/>
    </xsl:template>
    
    
    <!-- Missing exact equivalents -->
    <xsl:template match="HIS:tune">
        <note type="tune">
            <xsl:apply-templates select="node()|@*"/>
        </note>
    </xsl:template>
    
    <xsl:template match="HIS:translation">
        <note type="translation">
            <xsl:apply-templates select="node()|@*"/>
        </note>
    </xsl:template>

    
    <!-- Spekulative -->
    <xsl:template match="HIS:stageRole">
        <roleName>
            <xsl:apply-templates select="node()|@*"/>
        </roleName>
    </xsl:template>
    
    <xsl:template match="HIS:print">
        <fw>
            <xsl:apply-templates select="node()|@*"/>
        </fw>
    </xsl:template>
    
    <!-- HIS:typography ––> tei:scriptNote -->
    <xsl:template match="tei:physDesc">
        <xsl:copy>
            <xsl:apply-templates select="@* | node()"/>
            <xsl:for-each select="ancestor::tei:teiHeader/tei:encodingDesc/tei:editorialDecl/HIS:typography">
                <xsl:text>&#10;</xsl:text>
                <scriptDesc>
                    <xsl:text>&#10;</xsl:text>
                    <scriptNote>
                        <xsl:apply-templates select="node()|@*"/>
                    </scriptNote>
                    <xsl:text>&#10;</xsl:text>
                </scriptDesc>
                <xsl:text>&#10;</xsl:text>
            </xsl:for-each>
        </xsl:copy>
    </xsl:template>
    
    <xsl:template match="tei:teiHeader/tei:encodingDesc/tei:editorialDecl/HIS:typography"/>
    
    <!-- Potensiell fix for HIS:blockSeg, må sjekkes -->
    <xsl:template match="HIS:blockSeg[@type='transposition_lines']">
        <xsl:apply-templates select="node()"/>
    </xsl:template>
    
    <xsl:template match="tei:l[parent::HIS:blockSeg[@type='transposition_lines']]">
        <!-- group id is wrapper's @xml:id (first) or @corresp (partner) -->
        <xsl:variable name="gid"
            select="(parent::HIS:blockSeg/@xml:id, parent::HIS:blockSeg/@corresp)[1]"/>
        
        <!-- order label: 1 or 2, inferred from the first note inside the wrapper -->
        <xsl:variable name="ord"
            select="replace(normalize-space(string((parent::HIS:blockSeg/tei:note)[1])),
            '.*?([0-9]+).*', '$1')"/>
        
        <!-- position of this <l> within its wrapper (1..n) -->
        <xsl:variable name="n"
            select="count(preceding-sibling::tei:l) + 1"/>
        
        <l>
            <!-- copy all attributes except an existing xml:id -->
            <xsl:apply-templates
                select="@*[not(local-name() = 'id' and namespace-uri() = 'http://www.w3.org/XML/1998/namespace')]"/>
            
            <!-- derived id: tp_no8_1-1, tp_no8_1-2, tp_no8_2-1, ... -->
            <xsl:attribute name="xml:id" select="concat($gid, '_', $ord, '-', $n)"/>
            
            <xsl:apply-templates select="node()"/>
        </l>
    </xsl:template>
    
    <xsl:template match="HIS:blockSeg[@type='transposition_lines_braced']">
        <lg>
            <xsl:apply-templates select="@*|node()"/>
        </lg>
    </xsl:template>
    
    <xsl:template match="HIS:blockSeg">
        <seg>
            <xsl:apply-templates select="@*|node()"/>
        </seg>
    </xsl:template>
    
</xsl:stylesheet>
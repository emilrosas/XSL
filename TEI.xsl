<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0" xmlns="http://www.tei-c.org/ns/1.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:tei="http://www.tei-c.org/ns/1.0"
    xmlns:HIS="http://www.example.org/ns/HIS" exclude-result-prefixes="#all">

    <xsl:preserve-space elements="*"/>

    <xsl:output omit-xml-declaration="yes" indent="no"/>
    


    <!--Identity template-->
    <xsl:template match="node()|@*">
        <xsl:copy>
            <xsl:apply-templates select="node()|@*"/>
        </xsl:copy>
    </xsl:template>

    <!--Change namespace for common elements, copy all attributes and child elements-->
    <xsl:template match="HIS:hisSp">
        <sp>
            <xsl:apply-templates select="node()|@*"/>
        </sp>
    </xsl:template>
    
    
    <!--NB NB NB NB NB NB NB-->
    <!--Make sure that this is not needed before transformation-->
    <!--Remove @var attributes on variantEncoding, just used for internal markings-->
    <xsl:template match="HIS:hisRdg">
        <rdg>
            <xsl:apply-templates select="node()|@*[name() != 'var']"/>
        </rdg>
    </xsl:template>
    
    <!--Change namespace to tei-->
    <xsl:template match="HIS:hisRef">
        <ref>
            <xsl:apply-templates select="node()|@*"/>
        </ref>
    </xsl:template>
    
    <!--HIS:clarification, inline and unspecified, changed to retrace-->
    <xsl:template match="HIS:clarification[@place='inline' or not(@place)]">
        <retrace>
            
            <xsl:variable name="h" select="string((@hand, @scribe)[1])"/>
            
            <xsl:if test="$h">
                <xsl:attribute name="hand">
                    <xsl:value-of select="if ($h = 'HI') then 'HI-1' else $h"/>
                </xsl:attribute>
            </xsl:if>
            
            <xsl:apply-templates select="node()|@* except @place, @hand, @scribe"/>
        </retrace>
    </xsl:template>
    
    <!--HIS:clarification offline changed to add-->
    <xsl:template match="HIS:clarification[@place='offline']">
        <add>
            
            <xsl:variable name="h" select="string((@hand, @scribe)[1])"/>
            
            <xsl:if test="$h">
                <xsl:attribute name="hand" select="if ($h = 'HI') then 'HI-1' else $h"/>
            </xsl:if>
            
            <xsl:apply-templates select="node()|@* except @hand, @scribe"/>
        </add>
    </xsl:template>
    
    <!--Convert deleted sections to delSpan-->
    <xsl:template match="HIS:hisDel[HIS:hisSp or HIS:hisDiv or count(*) > 2]">
        
        <xsl:variable name="id" select="concat('delSpan-', generate-id())"/>
        
        <delSpan spanTo="#{$id}-end">
            <xsl:variable name="h" select="normalize-space(string((@hand, @scribe)[1]))"/>
            
            <xsl:if test="$h">
                <xsl:attribute name="hand" select="if ($h = ('HI', 'HI-h1')) then 'HI-1' else if ($h = ('HI-h2', 'HI_2')) then 'HI-2' else $h"/>
            </xsl:if>
            
            <xsl:variable name="r" select="normalize-space(string((@rend)[1]))"/>
            
            <xsl:if test="$r">
                <xsl:attribute name="rend" select="if ($r = 'diaogonalOverstrike') then 'diagonalOverstrike' else if ($r = ('overwrite', 'overwriten')) then 'overwritten' else if ($r = 'overwritten overstrike') then 'overstrike overwritten' else $r"/>
            </xsl:if>
            
            <xsl:apply-templates select="(@* except (@hand, @scribe, @rend))"/>
        </delSpan>
        
        <xsl:apply-templates select="node()"/>
        
        <anchor xml:id="{$id}-end"/>
    </xsl:template>
    
    <!--Change namespace to tei, scribe attribute to hand-->
    <xsl:template match="HIS:hisDel">
        <del>
            <xsl:variable name="h" select="normalize-space(string((@hand, @scribe)[1]))"/>
            
            <xsl:if test="$h">
                <xsl:attribute name="hand" select="if ($h = ('HI', 'HI-h1')) then 'HI-1' else if ($h = ('HI-h2', 'HI_2')) then 'HI-2' else $h"/>
            </xsl:if>
            
            <xsl:variable name="r" select="normalize-space(string(@rend)[1])"/>
            
            <xsl:if test="$r">
                <xsl:attribute name="rend" select="if ($r = 'diaogonalOverstrike') then 'diagonalOverstrike' else if ($r = ('overwrite', 'overwriten')) then 'overwritten' else if ($r = 'overwritten overstrike') then 'overstrike overwritten' else $r"/>
            </xsl:if>
            
            <xsl:apply-templates select="node()|(@* except (@hand, @scribe, @rend))"/>
        </del>
    </xsl:template>
    
    <!--Convert added sections to addSpan-->
    <xsl:template match="HIS:hisAdd[HIS:hisSp or HIS:hisDiv or count(*) > 2]">
        <xsl:variable name="id" select="concat('addSpan-', generate-id())"/>
        <addSpan spanTo="#{$id}-end">
            
            <xsl:variable name="h" select="normalize-space(string((@hand, @scribe)[1]))"/>
            
            <xsl:if test="$h">
                <xsl:attribute name="hand" select="if ($h = ('HI', 'HI-h1')) then 'HI-1' else if ($h = ('HI-h2', 'HI_2')) then 'HI-2' else $h"/>
            </xsl:if>
            
            <xsl:variable name="r" select="normalize-space(string(@rend[1]))"/>
            
            <xsl:if test="$r">
                <xsl:attribute name="rend" select="if ($r = 'diaogonalOverstrike') then 'diagonalOverstrike' else if ($r = ('overwrite', 'overwriten')) then 'overwritten' else if ($r = 'overwritten overstrike') then 'overstrike overwritten' else $r"/>
            </xsl:if>
            
            <xsl:variable name="p" select="normalize-space(string((@place, @type)[1]))"/>
            
            <xsl:if test="$p">
                <xsl:attribute name="place" select="if ($p = ('infraline', 'infraLinear')) then 'infralinear' else if ($p = 'innline') then 'inline' else $p"/>
            </xsl:if>
            
            <xsl:apply-templates select="(@* except (@hand, @scribe, @rend, @place, @type))"/>
        </addSpan>
        <xsl:apply-templates select="node()"/>
        <anchor xml:id="{$id}-end"/>
    </xsl:template>
    
    <!--Change namespace to tei-->
    <xsl:template match="HIS:hisAdd">
        <add>
            
            <xsl:variable name="h" select="normalize-space(string((@hand, @scribe)[1]))"/>
                <xsl:if test="$h">
                    <xsl:attribute name="hand" select="if ($h = ('HI', 'HI-h1')) then 'HI-1' else if ($h = ('HI-h2', 'HI_2')) then 'HI-2' else $h"/>
                </xsl:if>
                
            <xsl:variable name="r" select="normalize-space(string(@rend[1]))"/>
                <xsl:if test="$r">
                    <xsl:attribute name="rend" select="if ($r = 'diaogonalOverstrike') then 'diagonalOverstrike' else if ($r = ('overwrite', 'overwriten')) then 'overwritten' else if ($r = 'overwritten overstrike') then 'overstrike overwritten' else $r"/>
                </xsl:if>
            
            <xsl:variable name="p" select="normalize-space(string((@place, @type)[1]))"/>
                <xsl:if test="$p">
                    <xsl:attribute name="place" select="if ($p = ('infraline', 'infraLinear')) then 'infralinear' else if ($p = 'innline') then 'inline' else $p"/>
                </xsl:if>
                
            <xsl:apply-templates select="node()|@* except (@place, @hand, @scribe, @type, @rend)"/>
        </add>
    </xsl:template>

    <!--Change namespace to tei-->
    <xsl:template match="HIS:hisMsDesc">
        <msDesc>
            <xsl:variable name="t" select="normalize-space(string(@type)[1])"/>
            
            <xsl:if test="$t">
                <xsl:attribute name="type" select="if ($t = 'workingManuskript') then 'workingManuscript' else $t"/>
            </xsl:if>
            <xsl:apply-templates select="node()|(@* except @type)"/>
        </msDesc>
    </xsl:template>

    <!--NB NB NB NB NB NB NB NB-->
    <!--ILLEGAL-->
    <!--Change namespace to tei-->
    <xsl:template match="HIS:translation">
        <translation>
            <xsl:apply-templates select="node()|@*"/>
        </translation>
    </xsl:template>

    <!--Change namespace to tei-->
    <xsl:template match="HIS:hisCastGroup">
        <castGroup>
            <xsl:apply-templates select="node()|@*"/>
        </castGroup>
    </xsl:template>
    
    <!--Change namespace to tei-->
    <xsl:template match="HIS:hisNote">
        <note>
            <xsl:apply-templates select="node()|@*"/>
        </note>
    </xsl:template>

    <!--Change namespace to tei-->
    <xsl:template match="HIS:hisCastList">
        <castList>
            <xsl:apply-templates select="node()|@*"/>
        </castList>
    </xsl:template>

    <!--Change namespace to tei-->
    <xsl:template match="HIS:hisDocImprint">
        <docImprint>
            <xsl:apply-templates select="node()|@*"/>
        </docImprint>
    </xsl:template>

    <!--Change namespace to tei-->
    <xsl:template match="HIS:typography"> <!-- få med i ny -->
        <typeNote>
            <xsl:apply-templates select="node()|@*"/>
        </typeNote>
    </xsl:template>

    <!--Change namespace to tei-->
    <xsl:template match="HIS:print"><!-- få med i ny -->
        <print>
            <xsl:apply-templates select="node()|@*"/>
        </print>
    </xsl:template>

    <!--Change namespace to tei-->
    <xsl:template match="HIS:hisGloss">
        <gloss>
            <xsl:apply-templates select="node()|@*"/>
        </gloss>
    </xsl:template>

    <!--Change namespace to tei-->
    <xsl:template match="HIS:hisTerm">
        <term>
            <xsl:apply-templates select="node()|@*"/>
        </term>
    </xsl:template>

    <!--Change namespace to tei-->
    <xsl:template match="HIS:hisStage">
        <stage>
            <xsl:apply-templates select="node()|@*"/>
        </stage>
    </xsl:template>

    <!--Change namespace to tei-->
    <xsl:template match="HIS:hisDiv">
        <div>
            <xsl:apply-templates select="node()|@*"/>
        </div>
    </xsl:template>
    
    <!--Change HIS:synopticViewPtr to ptr-->
    <xsl:template match="HIS:synopticViewPtr">
        <ptr>
            <xsl:choose>
                <xsl:when test="contains(@type, '_')">
                    <xsl:attribute name="type" select="substring-before(@type, '_')"/>
                    <xsl:attribute name="subtype" select="substring-after(@type, '_')"/>
                </xsl:when>
                <xsl:otherwise>
                    <xsl:attribute name="type" select="@type"/>
                </xsl:otherwise>
            </xsl:choose>
            <xsl:attribute name="xml:id" select="@xml:id"/>
        </ptr>
    </xsl:template>
    
    
    <!--Change @scribe to @hand on fw elements-->
    <xsl:template match="tei:fw[@scribe]">
        <xsl:copy>
            <xsl:copy-of select="@* except @scribe"/>
            <xsl:attribute name="hand" select="@scribe"/>
            <xsl:apply-templates select="node()"/>
        </xsl:copy>
    </xsl:template>
    
    <!--Concat value of subtype on app elements to comply with value rules-->
    <xsl:template match="tei:app[@subtype]">
        <xsl:copy>
            <xsl:copy-of select="@* except @subtype"/>
            <xsl:attribute name="subtype" select="replace(normalize-space(@subtype), '\s+', '_')"/>
            <xsl:apply-templates select="node()"/>
        </xsl:copy>
    </xsl:template>
    
    
    <!--Change HIS:stageRole to roleName, attribute from who to role-->
    <xsl:template match="HIS:stageRole">
        <roleName>
            <xsl:copy-of select="@* except @who"/>
            <xsl:if test="@who">
                <xsl:attribute name="role" select="@who"/>
            </xsl:if>
            <xsl:apply-templates select="node()"/>
        </roleName>
    </xsl:template>

    <!--Potential fix for HIS:letterinfo by changing to accMat, reordering necessary to bring objectDesc as first child-->
    <xsl:template match="HIS:letterinfo">
        <physDesc>
            <xsl:text>&#10;</xsl:text>
            <xsl:apply-templates select="tei:physDesc/tei:objectDesc"/>
            <xsl:text>&#10;</xsl:text>
            <accMat type="letter">
                <xsl:for-each
                    select="node()[not(self::tei:physDesc) and not(self::text()[normalize-space() = ''])]">
                    <xsl:text>&#10;</xsl:text>
                    <xsl:apply-templates select="."/>
                </xsl:for-each>
                <xsl:text>&#10;</xsl:text>
            </accMat>
            <xsl:text>&#10;</xsl:text>
        </physDesc>
    </xsl:template>
    <xsl:template match="HIS:letterinfo/text()[normalize-space() = '']"/>
    
    <!--Replace @scribe to @hand in div elements-->
    <xsl:template match="tei:div/@scribe">
        <xsl:attribute name="hand">
            <xsl:value-of select="."/>
        </xsl:attribute>
    </xsl:template>

    <!--Replace @realMet with @real-->
    <xsl:template match="@realMet">
        <xsl:attribute name="real">
            <xsl:value-of select="."/>
        </xsl:attribute>
    </xsl:template>
    
    <!--Replace realRhyme with rhyme-->
    <xsl:template match="tei:l/@realRhyme">
        <xsl:attribute name="rhyme" select="replace(., '\s+', '-')"/>
    </xsl:template>
    
    
    <!--NB NB NB NB NB NB NB NB-->
    <!--Also add an, realAn and realRhyme if we want to keep them-->
    <!--Change namespace, @versetype to @type and @realMet to @real-->
    <xsl:template match="HIS:hisLg">
        <lg>
            <xsl:if test="@versetype">
                <xsl:attribute name="type">
                    <xsl:value-of select="replace(@versetype, '\s+', '-')"/>
                </xsl:attribute>
            </xsl:if>
            <xsl:if test="@realMet">
                <xsl:attribute name="real">
                    <xsl:value-of select="replace(@realMet, '\s+', '-')"/>
                </xsl:attribute>
            </xsl:if>
            <xsl:if test="@realRhyme">
                <xsl:attribute name="rhyme">
                    <xsl:value-of select="replace(@realRhyme, '\s+', '-')"/>
                </xsl:attribute>
            </xsl:if>
            <xsl:copy-of
                select="@xml:id|@type|@n|@xml:lang|@xml:space|@rend|@part|@met|@rhyme|@an|@realAn"/>
            <xsl:apply-templates select="node()"/>
        </lg>
    </xsl:template>

    <!--Change diacrit element to <>? Don't really understand this element-->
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
    
    <!--Removes type attribute from p elements when it is for general comments-->
    <xsl:template match="tei:p[@type = 'generalComm']/@type"/>
    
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
    
    <!--Change attribute targets to target on join elements-->
    <xsl:template match="tei:join/@targets">
        <xsl:attribute name="target">
            <xsl:value-of select="."/>
        </xsl:attribute>
    </xsl:template>
    
    
    <xsl:template match="tei:titlePart/@type[. = 'Desc']">
        <xsl:attribute name="type">desc</xsl:attribute>
    </xsl:template>
    
    <xsl:template match="tei:speaker/@rend[. = 'underline']">
        <xsl:attribute name="rend">underlined</xsl:attribute>
    </xsl:template>
    
    <xsl:template match="tei:signed/@rend[. = 'capSmallcap']">
        <xsl:attribute name="rend">smallCaps</xsl:attribute>
    </xsl:template>
    
    <xsl:template match="tei:hi">
        <hi>
            <xsl:variable name="r" select="normalize-space(string(@rend)[1])"/>
            <xsl:attribute name="rend" select="if ($r = 'italics') then 'italic' else if ($r = 'inital') then 'initial' else $r"/>
            <xsl:apply-templates select="node()|(@* except @rend)"/>
        </hi>
    </xsl:template>
    
    <!--Change attribute from scribe to hand on seg and text elements-->
    <xsl:template match="tei:seg/@scribe|tei:text/@scribe">
        <xsl:attribute name="hand">
            <xsl:value-of select="."/>
        </xsl:attribute>
    </xsl:template>
    
    <!--Removes HIS:spOpener entirely, but keeps children-->
    <xsl:template match="HIS:spOpener">
        <xsl:apply-templates select="node()"/>
    </xsl:template>

    <!--Remove attributes from respStmt - they are represented as values of the element-->
    <xsl:template match="tei:respStmt/@type"/>
    
    <!--Remove @gathering from pb - represented in following fw element-->
    <xsl:template match="tei:pb/@gathering"/>
    
    <xsl:template match="tei:pb">
        <pb>
            <xsl:variable name="ed" select="normalize-space(string(@ed)[1])"/>
            
            <xsl:if test="$ed">
                <xsl:attribute name="ed" select="if ($ed = 'hu') then 'HU' else if ($ed = 'HIS') then 'HISb' else if ($ed = 'faskBase') then 'faksBase' else $ed"/>
            </xsl:if>
            <xsl:apply-templates select="node()|(@* except @ed)"/>
        </pb>
    </xsl:template>
    
    <xsl:template match="tei:corr/@resp[.='HI']">
        <xsl:attribute name="resp">HI-1</xsl:attribute>
    </xsl:template>
    
    <xsl:template match="tei:emph/@hand[.='HI']">
        <xsl:attribute name="hand">HI-1</xsl:attribute>
    </xsl:template>
    
    <xsl:template match="tei:handNote">
        <handNote>
            <xsl:variable name="medium" select="normalize-space(string(@medium)[1])"/>
            <xsl:attribute name="medium" select="if ($medium = 'pen_black') then 'pen-black' else if ($medium = 'pencil1') then 'pencil' else if ($medium = 'pencil_red') then 'pencil-red' else if ($medium = 'pen_blue') then 'pen-blue' else if ($medium = ('ink-brown', 'pen_brown')) then 'pen-brown' else $medium"/>
            
            <xsl:variable name="s" select="normalize-space(string(@scribe))"/>
            <xsl:if test="$s">
                <xsl:attribute name="scribe" select="if ($s = ('HI', 'HI_1', 'HI-h1')) then 'HI-1' else if ($s = ('HI-h2', 'HI_2')) then 'HI-2' else if ($s = 'HI-h3') then 'HI-3' else $s"/>
            </xsl:if>
            
            <xsl:variable name="id" select="normalize-space(string(@xml:id)[1])"/>
            <xsl:if test="$id">
                <xsl:attribute name="xml:id" select="if ($id = ('HI', 'HI_1', 'HI-h1')) then 'HI-1' else if ($id = ('HI-h2', 'HI_2')) then 'HI-2' else if ($id = 'HI-h3') then 'HI-3' else $id"/>
            </xsl:if>
            
            <xsl:apply-templates select="node()|(@* except (@medium, @scribe, @xml:id))"/>
        </handNote>
    </xsl:template>
    
    <!--Remove @type from teiHeader-->
    <xsl:template match="tei:teiHeader/@type"/>
    
    <!--Remove type attributes from variantEncoding-->
    <xsl:template match="tei:variantEncoding/@type"/>
    
    <!--Remove first attributes on line elements-->
    <xsl:template match="tei:l/@first"/>
    
    <!--Change HIS:tune to note-->
    <xsl:template match="HIS:tune">
        <note>
            <xsl:apply-templates select="node()|@*"/>
        </note>
    </xsl:template>
    
    
    <!--Endre HIS:envelope til envelope – om vi beholder envelope-->
    <!--<xsl:template match="HIS:envelope">
        <envelope>
            <xsl:variable name="t" select="normalize-space(@type)"/>
            
            <xsl:if test="@type">
                <xsl:attribute name="type"
                    select="if (lower-case($t) = 'envelope') then 'envelope' else $t"/>
            </xsl:if>
            
            <xsl:apply-templates select="node() | (@* except @type)"/>
        </envelope>
    </xsl:template>-->
    

    
    <!--Remove all an, realAn and realRhyme attributes for testing purposes
    <xsl:template match="@an|@realAn|@realRhyme"/>-->

</xsl:stylesheet>

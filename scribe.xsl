<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:tei="http://www.tei-c.org/ns/1.0"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns="http://www.tei-c.org/ns/1.0"
    exclude-result-prefixes="#all">
    
    <xsl:mode on-no-match="shallow-copy"/>
    
    <!-- Key: slå opp handNote via xml:id ELLER scribe -->
    <xsl:key name="hnById" match="tei:handNote" use="(@xml:id, @scribe)"/>
    
    <!-- Robust test: gammel HI-id (…-HI, …_HI, …-HI-1 osv.) -->
    <xsl:function name="tei:is-old-hi" as="xs:boolean">
        <xsl:param name="s" as="xs:string?"/>
        <xsl:variable name="v" select="normalize-space(string($s))"/>
        <xsl:sequence select="$v != '' and matches($v, '.*([-_]HI)(-\d+)?$')"/>
    </xsl:function>
    
    <!-- Normaliser handNote-tekst for klassifisering -->
    <xsl:function name="tei:norm" as="xs:string">
        <xsl:param name="hn" as="element(tei:handNote)"/>
        <!--
    Normalisering for robust matching:
    - slå sammen p-tekst
    - fjern tegnsetting
    - lower-case
    - normaliser norske bokstaver slik at "hovedhånd" matcher "hovedhand"
  -->
        <xsl:variable name="t0"
            select="lower-case(replace(normalize-space(string-join($hn//tei:p//text(), ' ')), '\p{P}+', ''))"/>
        <xsl:sequence select="
            replace(
            replace(
            replace($t0, 'å', 'a'),
            'ø', 'o'),
            'æ', 'ae')
            "/>
    </xsl:function>
    
    
    <!-- Klassifiser HI-handNote til lesbar ID -->
    <xsl:function name="tei:hi-id" as="xs:string">
        <xsl:param name="hn" as="element(tei:handNote)"/>
        <xsl:variable name="t" select="tei:norm($hn)"/>
        <xsl:variable name="med" select="lower-case(normalize-space(string($hn/@medium)))"/>
        
        <!-- Guard: map kun til HI_* hvis teksten faktisk peker på Henrik Ibsen -->
        <xsl:sequence select="
            if (not(contains($t, 'henrik ibsen') or contains($t, 'ibsen')))
            then 'HI_other'
            else if (contains($t, 'signatur') or contains($t, 'underskrift'))
            then 'HI_signature'
            else if (contains($t, 'adressetekst') or contains($t, 'adresse'))
            then 'HI_address'
            else if (contains($t, 'hovedhand') and (contains($t, 'blekk') or $med = 'pen' or starts-with($med,'pen')))
            then 'HI_main_ink'
            else if (contains($t, 'hovedhand'))
            then 'HI_main'
            else 'HI_other'
            "/>
    </xsl:function>
    
    
    <!-- Rewrite @hand og @scribe overalt (inkl. # og lister) -->
    <xsl:template match="@hand | @scribe">
        <xsl:variable name="doc" select="root(.)"/>
        <xsl:variable name="val" select="normalize-space(string(.))"/>
        
        <xsl:attribute name="{name()}">
            <xsl:for-each select="tokenize($val, '\s+')">
                <xsl:variable name="tok" select="."/>
                <xsl:variable name="hash" select="starts-with($tok,'#')"/>
                <xsl:variable name="bare" select="if ($hash) then substring($tok,2) else $tok"/>
                <xsl:variable name="hn" select="key('hnById', $bare, $doc)[1]"/>
                <xsl:variable name="mapped" select="if (exists($hn) and tei:is-old-hi($bare)) then tei:hi-id($hn) else ()"/>
                
                <xsl:value-of select="
                    if (exists($mapped))
                    then concat(if ($hash) then '#' else '', $mapped)
                    else $tok
                    "/>
                
                <xsl:if test="position() != last()">
                    <xsl:text> </xsl:text>
                </xsl:if>
            </xsl:for-each>
        </xsl:attribute>
    </xsl:template>
    
    
    <!-- Konsolider handNotes: bare HI, alle andre beholdes -->
    <xsl:template match="tei:handNotes">
        <xsl:variable name="doc" select="root(.)"/>
        <xsl:variable name="allHN" select="$doc//tei:handNote"/>
        
        <!-- Finn hvilke HI-kategorier som faktisk finnes i dette dokumentet -->
        <xsl:variable name="hiNeeded" as="xs:string*"
            select="distinct-values(
            for $hn in $allHN[tei:is-old-hi(string(@scribe)) or tei:is-old-hi(string(@xml:id))]
            return tei:hi-id($hn)
            )"/>
        
        <xsl:copy>
            <xsl:text>&#10;</xsl:text>
            
            <!-- Behold alle ikke-HI handNotes urørt -->
            <xsl:for-each select="tei:handNote[not(tei:is-old-hi(string(@scribe)) or tei:is-old-hi(string(@xml:id)))]">
                <xsl:apply-templates select="."/>
                <xsl:text>&#10;</xsl:text>
            </xsl:for-each>
            
            <!-- Legg inn lesbare HI-handNotes (kun de som trengs) -->
            <xsl:if test="exists($hiNeeded)">
                <handNote xml:id="HI_main" scribe="HI" scope="major">
                    <p>Henrik Ibsen. Hovedhånd.</p>
                </handNote><xsl:text>&#10;</xsl:text>
                
                <xsl:if test="$hiNeeded = 'HI_main_ink'">
                    <handNote xml:id="HI_main_ink" scribe="HI" medium="pen" scope="major">
                        <p>Henrik Ibsen. Hovedhånd. Blekk.</p>
                    </handNote><xsl:text>&#10;</xsl:text>
                </xsl:if>
                
                <xsl:if test="$hiNeeded = 'HI_signature'">
                    <handNote xml:id="HI_signature" scribe="HI" scope="major">
                        <p>Henrik Ibsen. Signatur.</p>
                    </handNote><xsl:text>&#10;</xsl:text>
                </xsl:if>
                
                <xsl:if test="$hiNeeded = 'HI_address'">
                    <handNote xml:id="HI_address" scribe="HI" scope="major">
                        <p>Henrik Ibsen. Adressetekst.</p>
                    </handNote><xsl:text>&#10;</xsl:text>
                </xsl:if>
                
                <xsl:if test="$hiNeeded = 'HI_other'">
                    <handNote xml:id="HI_other" scribe="HI" scope="major">
                        <p>Henrik Ibsen. Hånd.</p>
                    </handNote><xsl:text>&#10;</xsl:text>
                </xsl:if>
            </xsl:if>
            
        </xsl:copy>
    </xsl:template>
    
</xsl:stylesheet>


<!-- NOTAT -->
<!-- funkjson tei:hi-id bestemmer nå hva som skjer.  -->



<!-- mulige måter å linke på:

1a  <handNote corresp="brevID">
1b  <standOff>
        <linkGrp type="hand4letters">
            <link target="#HI_new_ID #brevID">
            –||–
        </linkGrp>
    </standOff>
2   Put handDesc in each letter msDesc (might be difficult for published letters)
3   Legg til @hand in-text – krever skripting



For blekkfarge er ikke @ink ett valid TEI attributt, vurder handNote/material,
concat i @medium (ink_blue) eller kun eksplisitt i p-elementet.
Evt. @ana som peker til teiHeader/encodingDesc/classDesc/taxonomy/category[@xml:id='ink-blue'] f.eks.
-->
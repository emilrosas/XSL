<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:tei="http://www.tei-c.org/ns/1.0"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns="http://www.tei-c.org/ns/1.0"
    exclude-result-prefixes="tei xs">
    
    <xsl:mode on-no-match="shallow-copy"/>
    
    <!-- 1) Robust test: "gammel HI-id" (B...-HI, B..._HI, ...-HI-1 osv.) -->
    <xsl:function name="tei:is-old-hi" as="xs:boolean">
        <xsl:param name="s" as="xs:string?"/>
        <xsl:variable name="v" select="normalize-space(string($s))"/>
        <xsl:sequence select="$v != '' and matches($v, '(^|.*)([-_]HI)(-\d+)?$')"/>
    </xsl:function>
    
    <!-- 2) Normaliser tekst for klassifisering -->
    <xsl:function name="tei:norm" as="xs:string">
        <xsl:param name="hn" as="element(tei:handNote)"/>
        <xsl:sequence select="
            lower-case(
            replace(
            normalize-space(string-join($hn//tei:p//text(), ' ')),
            '\p{P}+',
            ''
            )
            )
            "/>
    </xsl:function>
    
    <!-- 3) Klassifiser en HI-handNote til en av de lesbare IDene -->
    <xsl:function name="tei:hi-id" as="xs:string">
        <xsl:param name="hn" as="element(tei:handNote)"/>
        <xsl:variable name="t" select="tei:norm($hn)"/>
        <xsl:variable name="med" select="lower-case(normalize-space(string($hn/@medium)))"/>
        
        <xsl:sequence select="
            if (contains($t, 'signatur') or contains($t, 'underskrift')) then 'HI_signature'
            else if (contains($t, 'adressetekst') or contains($t, 'adresse')) then 'HI_address'
            else if (contains($t, 'hovedhand') and (contains($t, 'blekk') or $med = 'pen' or starts-with($med,'pen'))) then 'HI_main_ink'
            else if (contains($t, 'hovedhand')) then 'HI_main'
            else 'HI_other'
            "/>
    </xsl:function>
    
    <!-- 4) Hvilke HI-kategorier trengs i denne fila -->
    <xsl:variable name="hiNeeded" as="xs:string*"
        select="distinct-values(
        for $hn in //tei:handNote[tei:is-old-hi(string(@scribe)) or tei:is-old-hi(string(@xml:id))]
        return tei:hi-id($hn)
        )"/>
    
    <!-- 5) Rewrite @hand og @scribe overalt (inkl lister og #)
          FIX: send handNotes inn i funksjon (ingen // inni funksjon) -->
    <xsl:function name="tei:rewrite-one" as="xs:string">
        <xsl:param name="tok" as="xs:string"/>
        <xsl:param name="handNotes" as="element(tei:handNote)*"/>
        
        <xsl:variable name="hash" select="starts-with($tok,'#')"/>
        <xsl:variable name="bare" select="if ($hash) then substring($tok,2) else $tok"/>
        
        <xsl:variable name="hn"
            select="$handNotes[(string(@xml:id) = $bare or string(@scribe) = $bare)][1]"/>
        
        <xsl:variable name="mapped"
            select="if (exists($hn) and tei:is-old-hi($bare)) then tei:hi-id($hn) else ()"/>
        
        <xsl:sequence select="
            if (exists($mapped))
            then concat(if ($hash) then '#' else '', $mapped)
            else $tok
            "/>
    </xsl:function>
    
    <xsl:function name="tei:rewrite-list" as="xs:string">
        <xsl:param name="val" as="xs:string"/>
        <xsl:param name="handNotes" as="element(tei:handNote)*"/>
        
        <xsl:sequence select="
            string-join(
            for $t in tokenize(normalize-space($val), '\s+')
            return tei:rewrite-one($t, $handNotes),
            ' '
            )
            "/>
    </xsl:function>
    
    <xsl:template match="@hand | @scribe">
        <xsl:attribute name="{name()}"
            select="tei:rewrite-list(string(.), //tei:handNote)"/>
    </xsl:template>
    
    <!-- 6) Bygg ny, lesbar HI-seksjon i handNotes (kun for HI).
         Alle andre handNote beholdes som før. -->
    <xsl:template match="tei:handNotes">
        <xsl:copy>
            <xsl:text>&#10;</xsl:text>
            
            <!-- Behold alle ikke-HI handNotes urørt -->
            <xsl:for-each select="tei:handNote[not(tei:is-old-hi(string(@scribe)) or tei:is-old-hi(string(@xml:id)))]">
                <xsl:apply-templates select="."/>
                <xsl:text>&#10;</xsl:text>
            </xsl:for-each>
            
            <!-- Legg inn lesbare, konsoliderte HI handNotes (bare de som trengs) -->
            <xsl:if test="exists($hiNeeded)">
                <!-- alltid gi en base -->
                <tei:handNote xml:id="HI_main" scribe="HI" scope="major">
                    <tei:p>Henrik Ibsen. Hovedhånd.</tei:p>
                </tei:handNote><xsl:text>&#10;</xsl:text>
                
                <xsl:if test="$hiNeeded = 'HI_main_ink'">
                    <tei:handNote xml:id="HI_main_ink" scribe="HI" medium="pen" scope="major">
                        <tei:p>Henrik Ibsen. Hovedhånd. Blekk.</tei:p>
                    </tei:handNote><xsl:text>&#10;</xsl:text>
                </xsl:if>
                
                <xsl:if test="$hiNeeded = 'HI_signature'">
                    <tei:handNote xml:id="HI_signature" scribe="HI" scope="major">
                        <tei:p>Henrik Ibsen. Signatur.</tei:p>
                    </tei:handNote><xsl:text>&#10;</xsl:text>
                </xsl:if>
                
                <xsl:if test="$hiNeeded = 'HI_address'">
                    <tei:handNote xml:id="HI_address" scribe="HI" scope="major">
                        <tei:p>Henrik Ibsen. Adressetekst.</tei:p>
                    </tei:handNote><xsl:text>&#10;</xsl:text>
                </xsl:if>
                
                <xsl:if test="$hiNeeded = 'HI_other'">
                    <tei:handNote xml:id="HI_other" scribe="HI" scope="major">
                        <tei:p>Henrik Ibsen. Hånd.</tei:p>
                    </tei:handNote><xsl:text>&#10;</xsl:text>
                </xsl:if>
            </xsl:if>
            
        </xsl:copy>
    </xsl:template>
    
</xsl:stylesheet>

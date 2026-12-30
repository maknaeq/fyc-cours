-- Filtre pandoc pour l'export docx (appelé par scripts/build.sh).
--
-- Tous les exports :
--   - sans titre en métadonnées, le premier titre de niveau 1 devient le titre
--     du document (page de titre) ;
--   - un titre déjà numéroté à la main (« 1. », « 2.3 », « Chapitre 02 : »,
--     « 02 : ») n'est pas renuméroté par --number-sections ;
--   - avec la métadonnée toc-title, un sommaire déjà rempli (niveaux 1 et 2)
--     sur sa propre page, puis le contenu sur une nouvelle page ;
--   - les puces « - (a) … » deviennent une seule liste (a), (b), (c).
--
-- Documents d'un chapitre (métadonnée fyc-num, numéro du chapitre) :
--   - une séquence citée par son code (« S1.1 ») ou un lien vers un fichier du
--     cours affiche le nom du document livré, lu dans scripts/noms-livres.tsv,
--     précédé de son dossier s'il est dans un autre chapitre.
--
-- Questionnaire à part (métadonnée fyc-questionnaire, test de positionnement) :
--   - « vierge » sans réponses ni explications, « corrige » avec la bonne
--     réponse en gras et les explications ; pas de sommaire.
--
-- Export d'un chapitre (métadonnée fyc-chapitre) :
--   - le titre du README (« 00 : … ») devient « Chapitre 0 : … » sur la page
--     de titre, même si un autre fichier passe avant (accueil.md au 00) ;
--   - la fiche de suivi du README (durée, séquences, objectifs, auteurs) n'est
--     pas exportée ; ses sections (« Ressources ») passent en fin de
--     chapitre, en niveau 1 ;
--   - chaque fichier (cours, fil rouge, exercices, QCM) commence sur une
--     nouvelle page.
--
-- Corrigés des exercices (métadonnée fyc-corriges) :
--   - « retires » (docx du chapitre) : chaque section « ### Corrigé » est
--     remplacée par un renvoi au document de corrigés ;
--   - « seuls » (NN-exercices-corrige.docx) : énoncés, indices et corrigés,
--     titre donné par build.sh, titres de niveau 1 des fichiers retirés.

local PAGE_BREAK = pandoc.RawBlock('openxml',
  '<w:p><w:pPr><w:spacing w:before="0" w:after="0" w:line="20" w:lineRule="exact"/></w:pPr>'
  .. '<w:r><w:br w:type="page"/></w:r></w:p>')

local function is_hand_numbered(text)
  return text:match('^%d+[%.%s:]') ~= nil
      or text:match('^%d+%.%d') ~= nil
      or text:match('^Chapitre%s+%d') ~= nil
end

local function xml_escape(s)
  return (s:gsub('&', '&amp;'):gsub('<', '&lt;'):gsub('>', '&gt;'):gsub('"', '&quot;'))
end

-- Sommaire : champ TOC de Word déjà rempli avec les titres de niveaux 1 et 2.
-- Word le met à jour à l'ouverture (numéros de page) ; l'aperçu Drive et
-- Google Docs affichent les entrées telles quelles.
local function toc_block(title, blocks)
  local entries = {}
  for _, b in ipairs(blocks) do
    if b.t == 'Header' and b.level <= 2 then
      entries[#entries + 1] = { level = b.level, text = pandoc.utils.stringify(b.content) }
    end
  end
  if #entries == 0 then return nil end
  local x = {
    '<w:sdt><w:sdtPr><w:docPartObj><w:docPartGallery w:val="Table of Contents"/>'
    .. '<w:docPartUnique/></w:docPartObj></w:sdtPr><w:sdtContent>',
    '<w:p><w:pPr><w:pStyle w:val="TOCHeading"/></w:pPr><w:r><w:t xml:space="preserve">'
    .. xml_escape(title) .. '</w:t></w:r></w:p>',
  }
  for n, e in ipairs(entries) do
    local p = '<w:p><w:pPr><w:pStyle w:val="TOC' .. e.level .. '"/></w:pPr>'
    if n == 1 then
      p = p .. '<w:r><w:fldChar w:fldCharType="begin" w:dirty="true"/></w:r>'
        .. '<w:r><w:instrText xml:space="preserve">TOC \\o "1-2" \\h \\z \\u</w:instrText></w:r>'
        .. '<w:r><w:fldChar w:fldCharType="separate"/></w:r>'
    end
    p = p .. '<w:r><w:t xml:space="preserve">' .. xml_escape(e.text) .. '</w:t></w:r>'
    if n == #entries then
      p = p .. '<w:r><w:fldChar w:fldCharType="end"/></w:r>'
    end
    x[#x + 1] = p .. '</w:p>'
  end
  x[#x + 1] = '</w:sdtContent></w:sdt>'
  return pandoc.RawBlock('openxml', table.concat(x))
end

-- Questionnaire exporté à part (métadonnée fyc-questionnaire) :
--   - « vierge » : aucune case cochée, explications retirées ;
--   - « corrige » : la bonne réponse en gras, explications gardées.
local CHECKED, UNCHECKED = '\u{2612}', '\u{2610}'

local function is_explication(b)
  return b.t == 'Para' and b.content[1] and b.content[1].t == 'Strong'
      and pandoc.utils.stringify(b.content[1]):match('^Explications?%s*:') ~= nil
end

local function questionnaire(blocks, mode)
  local out = pandoc.Blocks({})
  local skip_list = false
  for _, b in ipairs(blocks) do
    if skip_list and b.t == 'BulletList' then
      skip_list = false
    elseif mode == 'vierge' and is_explication(b) then
      -- « **Explications :** » seul annonce une liste (une ligne par option).
      skip_list = #b.content <= 2
    else
      skip_list = false
      if b.t == 'BulletList' then
        for _, item in ipairs(b.content) do
          local first = item[1]
          if first and first.content and first.content[1]
              and first.content[1].t == 'Str' and first.content[1].text == CHECKED then
            if mode == 'vierge' then
              first.content[1].text = UNCHECKED
            else
              local rest = pandoc.Inlines({})
              for k = 3, #first.content do rest:insert(first.content[k]) end
              first.content = pandoc.Inlines({ first.content[1], first.content[2], pandoc.Strong(rest) })
            end
          end
        end
      end
      out:insert(b)
    end
  end
  return out
end

-- Noms des documents livrés (scripts/noms-livres.tsv).
local chapitre_courant
local noms_par_code, noms_par_fichier = {}, {}

local function lire_noms()
  local dossier = pandoc.path.directory(PANDOC_SCRIPT_FILE)
  for ligne in io.lines(pandoc.path.join({ dossier, 'noms-livres.tsv' })) do
    local chap, fichier, code, nom = ligne:match('^(%d+)\t([^\t]*)\t([^\t]*)\t([^\r]+)')
    if chap then
      local n = { chapitre = tonumber(chap), nom = nom:gsub("'", '’') }
      if fichier ~= '' then noms_par_fichier[tonumber(chap) .. '/' .. fichier] = n end
      if code ~= '' then noms_par_code[code] = n end
    end
  end
end

local function afficher(n)
  if not n then return nil end
  local dossier = ''
  if n.chapitre ~= chapitre_courant and not n.nom:match('%.zip') then
    dossier = 'Chapitre ' .. n.chapitre .. ' / '
  end
  return '«\u{a0}' .. dossier .. n.nom .. '\u{a0}»'
end

local function nom_livre(chapitre, fichier)
  return chapitre and afficher(noms_par_fichier[chapitre .. '/' .. fichier])
end

-- « S1.1 » dans un texte : le nom du document. Un code sans nom est une erreur.
local function nommer_codes(texte)
  return (texte:gsub('%f[%w]S%d%.%d%f[%D]', function(code)
    return afficher(noms_par_code[code]) or error('noms-livres.tsv : ' .. code .. ' manque')
  end))
end

-- « en S2.2 » devient « dans « ETAPE 2 … » ».
local function renvois_codes(inlines)
  for i, el in ipairs(inlines) do
    if el.t == 'Str' and el.text:match('S%d%.%d') then
      local avant = inlines[i - 2]
      if avant and avant.t == 'Str' and el.text:match('^S%d') then
        if avant.text == 'en' then avant.text = 'dans' end
        if avant.text == 'En' then avant.text = 'Dans' end
      end
      el.text = nommer_codes(el.text)
    end
  end
  return inlines
end

-- Corrigés des exercices : une section commence au titre de niveau 3
-- « Corrigé » et va jusqu'au titre suivant de niveau 3 ou moins.
local function is_corrige(b)
  return b.t == 'Header' and b.level == 3
      and pandoc.utils.stringify(b.content):match('^Corrigé') ~= nil
end

local function corriges(blocks, mode)
  local out = pandoc.Blocks({})
  local skipping = false
  local source = 'exercices.md'
  for _, b in ipairs(blocks) do
    if skipping and b.t == 'Header' and b.level <= 3 then
      skipping = false
    end
    if b.t == 'Header' and b.level <= 2 then
      source = pandoc.utils.stringify(b.content):match('^Cas pratique') and 'cas-pratique.md' or 'exercices.md'
    end
    if mode == 'retires' and is_corrige(b) then
      skipping = true
      local nom = nom_livre(chapitre_courant, source .. '#corrige')
      out:insert(pandoc.Para({ pandoc.Emph(pandoc.Inlines(
        'Le corrigé de cet exercice est dans ' .. (nom or 'un document à part') .. '.')) }))
    elseif mode == 'seuls' and b.t == 'Header' and b.level == 1 then
      -- Le titre du document vient de build.sh.
    elseif not skipping then
      out:insert(b)
    end
  end
  return out
end

-- Renvois vers un autre fichier du dépôt : le lien ne mènerait nulle part dans
-- un docx déposé sur Teams. On garde le texte et on dit où trouver le fichier.
local function renvoi(link)
  local cible = link.target
  if cible:match('^%a[%w+.-]*:') or cible:match('^#') then return nil end
  local chemin = cible:gsub('#.*$', '')
  if chapitre_courant then
    local chap = chemin:match('^%.%./0(%d)%-') or chapitre_courant
    local ancre = cible:match('#corrige$') or ''
    local nom = nom_livre(tonumber(chap), pandoc.path.filename(chemin) .. ancre)
    if nom and (chemin:match('^%.%./0%d%-[^/]+/[^/]+$') or not chemin:match('/')) then
      -- Le lien ne dit que le nom du fichier : on le remplace par le nom livré.
      if pandoc.utils.stringify(link.content) == pandoc.path.filename(chemin) then
        return pandoc.Str(nom)
      end
      local out = pandoc.List(link.content)
      out:insert(pandoc.Space())
      out:insert(pandoc.Str('(' .. nom .. ')'))
      return out
    end
  end
  if chemin:match('exercices%.md$') then return link.content end
  local ou
  if chemin:match('00%-presentation/') then
    ou = { pandoc.Str('(chapitre 00)') }
  else
    local dossier = chemin:gsub('README%.md$', '')
    local texte = pandoc.utils.stringify(link.content)
    if texte:gsub('/$', '') == dossier:gsub('/$', '') then
      ou = { pandoc.Str('(dossier du chapitre)') }
    else
      ou = { pandoc.Str('(dossier du chapitre, '), pandoc.Code(dossier), pandoc.Str(')') }
    end
  end
  local out = pandoc.List(link.content)
  out:insert(pandoc.Space())
  out:extend(ou)
  return out
end

-- « - (a) … » : pandoc lit une liste numérotée dans chaque puce, ce qui sort en
-- puce vide suivie d'une sous-liste. Quand toutes les puces sont dans ce cas,
-- on les réunit en une seule liste (a), (b), (c).
local function lettered_list(list)
  local items, attr = {}, nil
  for n, item in ipairs(list.content) do
    local sub = item[1]
    if #item ~= 1 or sub.t ~= 'OrderedList' or #sub.content ~= 1 then return nil end
    attr = attr or sub.listAttributes
    if sub.listAttributes.style ~= attr.style
        or sub.listAttributes.delimiter ~= attr.delimiter
        or sub.listAttributes.start ~= attr.start + n - 1 then
      return nil
    end
    items[n] = sub.content[1]
  end
  return attr and pandoc.OrderedList(items, attr)
end

function Pandoc(doc)
  if doc.meta['fyc-num'] then
    chapitre_courant = tonumber(pandoc.utils.stringify(doc.meta['fyc-num']))
    lire_noms()
  end
  doc = doc:walk({ Link = renvoi, BulletList = lettered_list })
  local meta, blocks = doc.meta, doc.blocks
  if meta['fyc-questionnaire'] then
    blocks = questionnaire(blocks, pandoc.utils.stringify(meta['fyc-questionnaire']))
  end
  if meta['fyc-corriges'] then
    blocks = corriges(blocks, pandoc.utils.stringify(meta['fyc-corriges']))
  end
  local chapitre = meta['fyc-chapitre'] ~= nil

  -- Titre du document : le premier H1 quand le front matter n'en donne pas.
  -- Chapitre : le H1 du README (« NN : … »), même s'il n'est pas le premier
  -- (au chapitre 00, accueil.md passe avant le README).
  local title_index
  if meta.title == nil then
    for i, b in ipairs(blocks) do
      if b.t == 'Header' and b.level == 1 then
        if not chapitre then title_index = i; break end
        title_index = title_index or i
        if pandoc.utils.stringify(b.content):match('^%d+%s*:') then
          title_index = i
          break
        end
      end
    end
  end
  if title_index then
    for i, b in ipairs(blocks) do
      if i == title_index then
        local title = pandoc.utils.stringify(b.content)
        if chapitre then
          title = title:gsub('^(%d+)%s*:%s*', function(n)
            return 'Chapitre ' .. tonumber(n) .. ' : '
          end)
        end
        if meta['fyc-questionnaire']
            and pandoc.utils.stringify(meta['fyc-questionnaire']) == 'corrige' then
          title = title .. ' : corrigé'
        end
        meta.title = pandoc.MetaInlines(pandoc.Inlines(title))
        blocks:remove(i)
        -- Chapitre : la fiche de suivi du README (ce qui précède son premier
        -- sous-titre) est interne et n'est pas exportée. Ses sections
        -- (« Ressources ») passent en fin de chapitre, en niveau 1.
        if chapitre then
          while #blocks >= i and blocks[i].t ~= 'Header' do
            blocks:remove(i)
          end
          local sections = pandoc.Blocks({})
          while #blocks >= i and not (blocks[i].t == 'Header' and blocks[i].level == 1) do
            local s = blocks:remove(i)
            if s.t == 'Header' then s.level = s.level - 1 end
            sections:insert(s)
          end
          blocks:extend(sections)
        end
        break
      end
    end
  end

  local out = pandoc.Blocks({})
  local toc_title = meta['toc-title'] and pandoc.utils.stringify(meta['toc-title'])
  local first_h1 = true
  for _, b in ipairs(blocks) do
    if b.t == 'Header' then
      if is_hand_numbered(pandoc.utils.stringify(b.content)) then
        b.classes:insert('unnumbered')
      end
      if chapitre and b.level == 1 then
        if not first_h1 then out:insert(PAGE_BREAK) end
        first_h1 = false
      end
    end
    out:insert(b)
  end
  if meta['fyc-questionnaire'] then
    -- Pas de sommaire pour un questionnaire : les questions commencent sur
    -- la page qui suit la page de titre.
    out:insert(1, PAGE_BREAK)
  elseif toc_title then
    local toc = toc_block(toc_title, out)
    if toc then
      out:insert(1, toc)
      out:insert(2, PAGE_BREAK)
    elseif chapitre_courant then
      -- Document court, sans sous-titre : la page de titre reste seule.
      out:insert(1, PAGE_BREAK)
    end
  end
  doc.blocks = out
  doc.meta = meta
  -- En dernier : la fiche de suivi du README, déjà retirée, cite d'anciens codes.
  if chapitre_courant then
    doc = doc:walk({
      Inlines = renvois_codes,
      CodeBlock = function(c)
        c.text = nommer_codes(c.text)
        return c
      end,
    })
  end
  return doc
end

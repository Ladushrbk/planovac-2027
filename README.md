# Ladunčin svět

Osobní appka na celý život (dřív Plánovač 2027, adresa zůstala) na jedné stránce (`index.html`, žádný build): denní návyky, nálada, spánek, voda, kroky, kalorie, váha a míry, cíle, 100 malých úkolů, knížky z ChapterLogu, zeď zážitků, vision board, odpočet, dopis sobě, odznaky a roční mřížka.

- Data jsou uložená v zařízení a po přihlášení se synchronizují do Supabase (stejný projekt a účet jako ChapterLog), tabulka `planner`, viz `schema.sql`.
- Záložky Knihy, Zeď a Peníze umí zobrazit i ChapterLog, Kalendář života a Prasátko (vložené ze sousedních repozitářů na stejné doméně, se sjednocenými barvami).
- Běží na GitHub Pages z větve `main` (root). Na mobilu jde přidat na plochu.

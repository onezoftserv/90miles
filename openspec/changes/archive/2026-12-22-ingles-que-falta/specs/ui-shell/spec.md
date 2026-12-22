## MODIFIED Requirements

### Requirement: Idioma
Ajustes SHALL offer an "Idioma" picker with Spanish and English, each named in its own language, Spanish on a fresh install, saved at once and kept across launches, in the title's and the run menu's Ajustes. With English chosen, the menus, the HUD with its meters and status words, the end-of-run summary, and the data's names and lines SHALL show in English where English exists, and in Spanish otherwise. The choice is never synced. It works the same with exactly 1 player, offline.

#### Scenario: Spanish by default
- **GIVEN** a fresh install on a system set to English
- **WHEN** the title shows
- **THEN** its buttons read in Spanish

#### Scenario: A solo run in English
- **GIVEN** an install with "Language: English" chosen
- **WHEN** one offline player starts a solo run
- **THEN** the title, the HUD's words and the run's lines read in English

#### Scenario: Switched back mid-run
- **GIVEN** a solo run in English
- **WHEN** the player picks "Idioma: Español" in the run menu's Ajustes
- **THEN** the HUD reads in Spanish from its next refresh, and the choice is saved

#### Scenario: Every menu line has English
- **GIVEN** the shell's scenes, the words the title, the pause and the summary keep in scripts, and the meters' scene
- **WHEN** each Spanish text is looked up in English
- **THEN** each has an entry that keeps its placeholders

#### Scenario: One player reads their end in English
- **GIVEN** one offline player with English chosen who died of thirst
- **WHEN** the summary shows
- **THEN** their row reads "Died (thirst)", and the learned skills, points and keepsakes under it are in English

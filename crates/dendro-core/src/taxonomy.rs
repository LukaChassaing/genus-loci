//! Botanical classification of the game's plants (`data/taxonomy.ron`, next to `data/species`): families,
//! genera, the parents of each hybrid, and the real ranks below the species (subspecies, variety, form,
//! cultivar group, cultivar) noted from the books. No effect on growth: it feeds the « Classification »
//! panel and the latin names shown by the front-end.
//!
//! A family is a fact about a genus, so it is written once per genus, not in each species file.

use serde::Deserialize;
use std::collections::BTreeMap;
use std::path::{Path, PathBuf};

/// A botanical family (« Fagaceae »).
#[derive(Debug, Clone, Default, Deserialize)]
pub struct Family {
    /// French name (« Fagacées »).
    pub fr: String,
    /// Other names accepted for the same family (« Compositae » for Asteraceae).
    #[serde(default)]
    pub autres_noms: Vec<String>,
}

/// A genus (« Quercus »).
#[derive(Debug, Clone, Default, Deserialize)]
pub struct Genus {
    /// Latin name of its family (a key of [`Taxonomy::familles`]).
    pub famille: String,
    /// French name of the group (« chênes »).
    pub fr: String,
    /// Family in the older Cronquist (1981) system, when it differs (« Hippocastanaceae »).
    #[serde(default)]
    pub ancienne_famille: String,
}

/// An interspecific hybrid (latin name with « × »).
#[derive(Debug, Clone, Default, Deserialize)]
pub struct Hybrid {
    /// Latin binomials of the two parents, in the game or not.
    pub parents: Vec<String>,
    pub source: String,
}

/// Rank below the species.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Deserialize)]
pub enum Rank {
    SousEspece,
    Variete,
    Forme,
    Groupe,
    Cultivar,
}

impl Rank {
    /// How the rank is written in a name: « subsp. », « var. », « f. », « Groupe », « » (cultivar).
    pub fn abbreviation(self) -> &'static str {
        match self {
            Rank::SousEspece => "subsp.",
            Rank::Variete => "var.",
            Rank::Forme => "f.",
            Rank::Groupe => "Groupe",
            Rank::Cultivar => "",
        }
    }

    /// Stable id for the front-end.
    pub fn id(self) -> &'static str {
        match self {
            Rank::SousEspece => "sous_espece",
            Rank::Variete => "variete",
            Rank::Forme => "forme",
            Rank::Groupe => "groupe",
            Rank::Cultivar => "cultivar",
        }
    }
}

/// A real taxon below a species of the game (« Fagus sylvatica f. pendula »).
#[derive(Debug, Clone, Deserialize)]
pub struct Taxon {
    /// Latin binomial of its species (as in `species:` of the species file).
    pub espece: String,
    pub rang: Rank,
    /// Epithet (« pendula ») or cultivar name (« Italica »).
    pub nom: String,
    /// French name, if any.
    #[serde(default)]
    pub fr: String,
    /// What sets it apart.
    #[serde(default)]
    pub note: String,
    /// Id of the closest hereditary trait of the game (`data/heredity.ron`), if any.
    #[serde(default, rename = "trait")]
    pub trait_id: String,
    pub source: String,
}

impl Taxon {
    /// Full name: « Fagus sylvatica f. pendula », « Populus nigra ‘Italica’ », « Rosa Groupe Alba ».
    pub fn full_name(&self) -> String {
        match self.rang {
            Rank::Cultivar => format!("{} ‘{}’", self.espece, self.nom),
            Rank::Groupe => format!("{} Groupe {}", self.espece, self.nom),
            r => format!("{} {} {}", self.espece, r.abbreviation(), self.nom),
        }
    }
}

/// The whole classification file.
#[derive(Debug, Clone, Default, Deserialize)]
pub struct Taxonomy {
    pub familles: BTreeMap<String, Family>,
    pub genres: BTreeMap<String, Genus>,
    #[serde(default)]
    pub hybrides: BTreeMap<String, Hybrid>,
    #[serde(default)]
    pub rangs: Vec<Taxon>,
}

impl Taxonomy {
    /// `taxonomy.ron` next to the species directory ([`crate::Genome::species_dir`]).
    pub fn path() -> PathBuf {
        let dir = crate::Genome::species_dir();
        dir.parent().unwrap_or(Path::new(".")).join("taxonomy.ron")
    }

    pub fn parse(text: &str) -> Result<Taxonomy, String> {
        ron::from_str(text).map_err(|e| e.to_string())
    }

    pub fn load(path: &Path) -> Result<Taxonomy, String> {
        let text = std::fs::read_to_string(path).map_err(|e| format!("{}: {e}", path.display()))?;
        Taxonomy::parse(&text).map_err(|e| format!("{}: {e}", path.display()))
    }

    /// The file next to the species ([`Taxonomy::path`]).
    pub fn read() -> Result<Taxonomy, String> {
        Taxonomy::load(&Taxonomy::path())
    }

    /// Genus of a latin name: its first word (« Populus × canescens » → « Populus »).
    pub fn genus_of(latin: &str) -> &str {
        latin.split_whitespace().next().unwrap_or("")
    }

    /// Family of a latin name, through its genus.
    pub fn family_of(&self, latin: &str) -> Option<&str> {
        self.genres.get(Taxonomy::genus_of(latin)).map(|g| g.famille.as_str())
    }

    /// Real ranks noted below a species.
    pub fn ranks_of<'a>(&'a self, latin: &'a str) -> impl Iterator<Item = &'a Taxon> + 'a {
        self.rangs.iter().filter(move |t| t.espece == latin)
    }
}

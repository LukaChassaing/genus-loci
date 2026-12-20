//! `data/taxonomy.ron` covers every species of the registry: each genus has its family, each hybrid its
//! parents, each noted rank a species of the game. Cheap: runs at every commit.

use dendro_core::taxonomy::{Rank, Taxonomy};
use dendro_core::Genome;
use std::collections::BTreeSet;

fn taxonomy() -> Taxonomy {
    Taxonomy::read().expect("data/taxonomy.ron se lit")
}

#[test]
fn every_species_has_a_genus_and_a_family() {
    let t = taxonomy();
    for g in Genome::registry() {
        let genus = Taxonomy::genus_of(&g.species);
        let Some(entry) = t.genres.get(genus) else {
            panic!("{} ({}) : genre « {genus} » absent de data/taxonomy.ron (ajouter le genre et sa famille)", g.id, g.species);
        };
        assert!(t.familles.contains_key(&entry.famille), "genre {genus} : famille « {} » absente de `familles`", entry.famille);
        assert!(!entry.fr.is_empty(), "genre {genus} : nom français vide");
    }
    for (f, fam) in &t.familles {
        assert!(f.ends_with("aceae"), "famille « {f} » : un nom de famille finit par -aceae");
        assert!(!fam.fr.is_empty(), "famille {f} : nom français vide");
    }
}

#[test]
fn latin_names_are_unique() {
    let mut seen = BTreeSet::new();
    for g in Genome::registry() {
        assert!(seen.insert(g.species.clone()), "deux espèces portent le nom latin « {} » (dont {})", g.species, g.id);
    }
}

#[test]
fn every_hybrid_has_its_parents() {
    let t = taxonomy();
    let latin: BTreeSet<&str> = Genome::registry().iter().map(|g| g.species.as_str()).collect();
    for g in Genome::registry() {
        if g.species.contains('×') {
            assert!(t.hybrides.contains_key(&g.species), "{} est un hybride : ses parents manquent dans `hybrides`", g.species);
        }
    }
    for (h, e) in &t.hybrides {
        assert!(latin.contains(h.as_str()), "hybride « {h} » : pas une espèce du jeu");
        assert_eq!(e.parents.len(), 2, "hybride {h} : deux parents");
        for p in &e.parents {
            assert_eq!(Taxonomy::genus_of(p), Taxonomy::genus_of(h), "hybride {h} : parent {p} d'un autre genre");
            assert!(p.split_whitespace().count() == 2, "hybride {h} : parent « {p} » n'est pas un binôme");
        }
        assert!(!e.source.is_empty(), "hybride {h} : source vide (ou [à sourcer])");
    }
}

#[test]
fn noted_ranks_belong_to_species_of_the_game() {
    let t = taxonomy();
    let latin: BTreeSet<&str> = Genome::registry().iter().map(|g| g.species.as_str()).collect();
    let heredity = std::fs::read_to_string(Genome::species_dir().parent().unwrap().join("heredity.ron")).unwrap();
    for r in &t.rangs {
        assert!(latin.contains(r.espece.as_str()), "{} : « {} » n'est pas une espèce du jeu", r.full_name(), r.espece);
        assert!(!r.source.is_empty(), "{} : source vide", r.full_name());
        if !r.trait_id.is_empty() {
            assert!(heredity.contains(&format!("id: \"{}\"", r.trait_id)), "{} : caractère « {} » absent de data/heredity.ron", r.full_name(), r.trait_id);
        }
        match r.rang {
            Rank::Cultivar | Rank::Groupe => assert!(r.nom.starts_with(char::is_uppercase), "{} : un cultivar prend une majuscule", r.full_name()),
            _ => assert!(r.nom.starts_with(char::is_lowercase), "{} : une épithète prend une minuscule", r.full_name()),
        }
    }
}

#[test]
fn full_names_follow_the_rules() {
    let t = Taxonomy::parse(
        r#"(familles: {}, genres: {}, rangs: [
            (espece: "Fagus sylvatica", rang: Forme, nom: "pendula", source: "s"),
            (espece: "Populus nigra", rang: Cultivar, nom: "Italica", source: "s"),
            (espece: "Acer cappadocicum", rang: SousEspece, nom: "lobelii", source: "s"),
        ])"#,
    )
    .unwrap();
    let names: Vec<String> = t.rangs.iter().map(|r| r.full_name()).collect();
    assert_eq!(names, ["Fagus sylvatica f. pendula", "Populus nigra ‘Italica’", "Acer cappadocicum subsp. lobelii"]);
}

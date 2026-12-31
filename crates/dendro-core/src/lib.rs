//! # dendro-core
//!
//! Engine-agnostic, deterministic tree growth simulation for *Dendrologia*.
//!
//! A [`Simulation`] grows one tree from a [`Genome`] (species traits, see
//! `data/species/*.ron`) in a procedural temperate-oceanic [`climate`]:
//! daily weather, a layered [`soil`] profile with its water balance,
//! phenology and productivity; bud-based shoot
//! growth with light competition (after Palubicki et al. 2009), Pressler /
//! pipe-model secondary growth recorded as annual [`Ring`]s, a root system
//! that responds to the soil (stylised where noted), and mesh output
//! ([`MeshData`]) for wood, leaves, structural and fine roots.
//!
//! ```no_run
//! use dendro_core::{Genome, Simulation};
//! let mut sim = Simulation::new(Genome::quercus_robur(), 42);
//! sim.advance_days(365 * 25);
//! println!("height {:.1} m, dbh {:.1} cm", sim.height_m(), sim.dbh_cm());
//! let wood = sim.wood_mesh();
//! # let _ = wood;
//! ```
//!
//! Determinism: same genome + seed + same call sequence => bit-identical
//! state on the same platform/build. All randomness is hashed from
//! `(seed, entity, year)`; the simulation is single-threaded.

pub mod climate;
pub mod crop;
pub mod floral;
pub mod flux;
pub mod fmath;
pub mod form;
pub mod genome;
pub mod heredity;
pub mod history;
mod growth;
pub mod hardiness;
mod math;
pub mod mechanics;
pub mod mesh;
pub mod perennation;
pub mod phenology;
pub mod taxonomy;
pub mod pruning;
pub mod rings;
mod rng;
mod roots;
pub mod save;
mod sim;
pub mod stems;
pub mod soil;
pub mod soil_extra;
pub mod tempgen;
pub mod vitality;
pub mod wind;

pub use climate::{ClimateParams, Greenhouse, SiteShift, Weather};
pub use crop::{BedState, CropEnd, CropHabit, CropRecord, CropState, CropTraits, GardenAction, HarvestOrgan, LeafKind, PlantInstance, ProduceInstance, ProduceShape, ProduceSurface, ProduceTraits, SoilPhTraits};
pub use heredity::{Breeding, Heredity, HeredityAxis};
pub use history::{Abandoned, History};
pub use stems::StemReport;
pub use floral::{FlowerInstance, FlowerKind, MAX_FLOWER_INSTANCES};
pub use flux::{Compartment, Flow, FlowUnit, FluxBudget, FluxGeometry, FluxPolyline, FluxSnapshot, GasSite, GasSiteKind};
pub use genome::{FloralTraits, FlowerPosition, FloweringSequence, GrowthForm, HabitTraits, VernalisationTraits, Inflorescence, LifeCycle, MeiosisKind, PerennationTraits, StemSection, Symmetry};
pub use genome::{BlossomShape, SamaraShape, BudLook, FruitCore, FruitKind, HuskLook, SeedLook, LeafType, MechanicsTraits, MycorrhizaType, SpeciesCategory, SymbiosisTraits};
pub use genome::{
    Architecture, BarkTraits, BioticTraits, Genome, GenomeError, LeafTraits, LongevityTraits, PhenologyTraits, Pigments, ReproductionTraits, RootTraits,
    Tolerances, WoodTraits,
};
pub use mechanics::{CriticalSpeeds, DynamicFactor, Dynamics, FailureMode, MechSegment, MechSite, MechanicsModel, MechanicsSnapshot, SegmentRole, WeakPoint, WindLoad};
pub use mesh::{MeshData, SprigInstances, SPRIG_STRIDE};
pub use phenology::{Phase, ReproStage, Season};
pub use pruning::{
    Action, BoleMetrics, CutKind, CutPreview, CutSpec, JournalEntry, LogEvent, PickHit, PruneMetrics, PruningTraits, ShootInfo, WoundState,
};
pub use rings::Ring;
pub use save::{Lineage, Replay, ReplayResult, SaveError, SaveFile, SaveMeta, SAVE_VERSION_MIN, SAVE_VERSION};
pub use vitality::{DeathCause, VitalityInfo};
pub use wind::{DamageKind, WindDamage, WindDebris};
pub use soil::{Horizon, HorizonKind, SoilError, SoilLayerState, SoilProfile};
pub use sim::{
    ShapeMetrics, Simulation, TreeStats, DAYS_PER_YEAR, FINE_ROOT_TRI_BUDGET, FLOWER_TRI_BUDGET, LEAF_TRI_BUDGET, ROOT_TRI_BUDGET,
    WOOD_TRI_BUDGET, WOOD_ZIGZAG_TRI_BUDGET,
};

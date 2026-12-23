# 12 - The Entity-Relationship Model

> Summary of lecture 12 of Databases 1. Not official material.

## Purpose
The E/R model is a drawing language for sketching a database design before building tables. It captures structure and some constraints but no operations. A finished E/R diagram is then translated into relations.

## Entity sets and attributes
> **Definition (entity set).** A collection of similar objects ("entities"), comparable to a class; drawn as a rectangle.

> **Definition (attribute).** A simple-valued property (number, string; no sets or records) of the entities of a set; drawn as an oval attached to its rectangle.

## Relationships
> **Definition (relationship).** A connection between two or more entity sets, drawn as a diamond with lines to each of them. Its value, the relationship set, is a set of tuples with one entity from each connected set.

A **multiway** relationship links three or more entity sets. It is needed when a fact involves all of them together, e.g. "student S takes course C with tutor T"; three binary relationships could not say which tutor belongs to which pair.

## Multiplicity of binary relationships
| Kind | Meaning | Drawing |
|---|---|---|
| many-many | each entity on either side can relate to many on the other | plain lines |
| many-one (E to F) | each E-entity relates to at most one F-entity | arrow into F |
| one-one | at most one partner in both directions | arrows into both |
| exactly one | each entity relates to exactly one target | rounded arrow |

> **Example.** `Advises` from Student to Professor is many-one (one advisor per student, any number of students per professor); `Heads` between Professor and Department can be one-one with a rounded arrow into Professor if every department must have a head.

A many-one relationship behaves like a functional dependency from the many side to the one side. For a multiway relationship, an arrow into F means: the other entity sets together determine a unique F-entity.

## Attributes on relationships, roles, subclasses
- **Relationship attribute:** a property of the combination, not of either entity, e.g. `grade` on `Takes(Student, Course)`. It can be replaced by an extra entity set (Grades) taking part in the relationship.
- **Roles:** when one entity set appears twice in a relationship, label each edge, e.g. `Prerequisite(Course as course, Course as requires)`.
- **Subclasses:** an `isa` triangle points to the superclass; the subclass has all superclass properties plus its own. Hierarchies are trees (no multiple inheritance).

> **Note (E/R vs. object-oriented).** In OO an object belongs to exactly one class. In E/R an entity has a component in every class of the hierarchy it belongs to, and being in a subclass implies being in all classes above it.

## Keys and weak entity sets
> **Definition (key).** A set of attributes on which no two entities of the set agree completely; drawn underlined. Every entity set needs one; in an isa hierarchy only the root has a key, shared by all subclasses.

> **Definition (weak entity set).** An entity set whose entities are only identified uniquely by also using the key of entities reached through one or more many-one *supporting* relationships.

- Drawn with a double rectangle; the supporting relationship has a double diamond and a rounded arrow (the supporting entity must exist).
- Key = its own underlined attributes plus the keys of the supporting entity sets.

> **Example.** `Room(number)` supported by `Building(name)` through `In`: room numbers repeat across buildings, so the key of Room is (number, building name).

## Design principles
1. **Avoid redundancy:** state each fact once. Storing the same fact twice wastes space and invites inconsistency.
2. **Do not overuse weak entity sets:** usually a unique ID can be created; weak sets are needed mainly when no central authority hands out IDs.
3. **Prefer an attribute to an entity set** unless the entity set has a nonkey attribute or is the "many" end of some many-one or many-many relationship.

> **Mistake.** Giving Book an attribute `publisher` *and* a relationship to a Publisher entity states the publisher twice; storing the publisher's address inside Book repeats it per book and loses it when the publisher has no books.

## From E/R diagrams to relations
> **Rule (basic translation).** Entity set becomes a relation with its attributes. Relationship becomes a relation whose attributes are the keys of the connected entity sets plus the relationship's own attributes.

```text
Student(id, name)             Course(code, title)
Takes(id, code, grade)        -- many-many relationship with attribute
Prerequisite(course, requires) -- roles become attribute names
```

> **Rule (combining).** The relation of entity set E may be merged with the relations of many-one relationships in which E is the "many" side, e.g. `Student(id, name, advisor)`.

> **Pitfall.** Merging E with a many-many relationship repeats E's attributes in every row and brings back redundancy.

**Weak entity sets:** their relation contains the full key, including the supporting sets' key attributes, plus own nonkey attributes. The supporting relationship needs no table of its own (unless it has attributes), since the weak relation already holds that information: `Room(number, building, capacity)`.

## Subclasses into relations
For `Vehicle(vin, make)` with subclass `Truck(load)`:

| Approach | Tables | Good for |
|---|---|---|
| E/R style | `Vehicle(vin, make)`, `Truck(vin, load)` | queries over all vehicles |
| object-oriented | `Vehicle(vin, make)` for non-trucks, `Truck(vin, make, load)` | queries only about trucks |
| NULLs | one `Vehicle(vin, make, load)`, load NULL for non-trucks | saving space when few attributes are NULL |

## In one minute
- Rectangles = entity sets, ovals = attributes, diamonds = relationships.
- Arrows show many-one (into the "one" side), arrows both ways one-one, rounded arrow "exactly one".
- Relationships may have attributes and roles; isa triangles model subclasses, entities live in every class they belong to.
- Each entity set has an underlined key; weak sets borrow keys via supporting many-one relationships.
- Design rules: no redundancy, few weak sets, attribute instead of entity set when nothing more is known.
- Translation: entity set to relation, relationship to relation of keys plus own attributes; merge many-one relationships into the "many" side only.
- Subclasses: E/R style, object-oriented, or one table with NULLs.

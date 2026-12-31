class_name Layers
## Which physics layer each kind of thing is on.

const GROUND := 1
const CARTS := 2
const DEBRIS := 4
const PEOPLE := 8
## Small pieces of cargo. They only touch the ground and each other.
const LOOSE_SCRAP := 16
## People on their feet.
const WALKERS := 32


use v5.14;
use warnings;

use HPB::Tech::Test::Giacom;
use HPB::Tech::Test::Giacom::Model::DuckDB;

HPB::Tech::Test::Giacom::set (model => HPB::Tech::Test::Giacom::Model::DuckDB::->new);

HPB::Tech::Test::Giacom->to_app;

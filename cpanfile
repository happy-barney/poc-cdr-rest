
requires q (Cpanel::JSON::XS);
requires q (DBD::DuckDB);
requires q (DBI);
requires q (Dancer2);
requires q (Moo);
requires q (Path::Tiny);
requires q (PerlX::Maybe);
requires q (Plack);
requires q (SQL::Abstract);
requires q (Syntax::Construct);
requires q (Text::CSV_XS);
requires q (Time::Piece);
requires q (Type::Library);
requires q (Type::Utils);
requires q (Types::Standard);
requires q (namespace::clean);

on q (test) => sub {
	requires q (Carp::Always);
	requires q (HTTP::Request);
	requires q (HTTP::Status);
	requires q (Plack::Test);
	requires q (Test::YAFT);
	requires q (require::relative);
};

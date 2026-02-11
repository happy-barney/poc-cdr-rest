
requires q (Path::Tiny);
requires q (Text::CSV_XS);
requires q (Time::Piece);
requires q (Type::Library);
requires q (Type::Utils);
requires q (Types::Standard);

on q (test) => sub {
	requires q (Carp::Always);
	requires q (Test::YAFT);
	requires q (require::relative);
};

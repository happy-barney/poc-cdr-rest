
requires q (Path::Tiny);

on q (test) => sub {
	requires q (Carp::Always);
	requires q (Test::YAFT);
	requires q (require::relative);
};

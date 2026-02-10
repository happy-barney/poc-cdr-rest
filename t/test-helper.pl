
use v5.14;
use warnings;

use Carp::Always; # Must come before Test::YAFT as far as it replaces $SIG{WARN}

use Path::Tiny;
use Test::YAFT;

sub fixture;
sub fixture_root;
sub test_root;

sub fixture {
	return fixture_root ()->child (@_);
}

sub fixture_root {
	return test_root->child (q (fixture));
}

sub test_root {
	return Path::Tiny::->new (__FILE__)->parent;
}

1;

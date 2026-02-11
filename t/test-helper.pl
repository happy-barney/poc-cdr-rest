
use v5.14;
use warnings;

use Carp::Always; # Must come before Test::YAFT as far as it replaces $SIG{WARN}

use Context::Singleton;
use Path::Tiny;
use Test::YAFT;

use HPB::Tech::Test::Giacom::Model;

my $SINGLETON_MODEL              = q (singleton-model);
my $SINGLETON_TESTING_CONSTRAINT = q (singleton-testing-constraint);

sub fixture;
sub fixture_root;
sub test_root;

sub _deduce_undef {
	my ($singleton) = @_;

	return
		unless try_deduce $singleton
		;

	return deduce $singleton;
}

sub arrange_model (&) {
	my ($code) = @_;

	arrange { $SINGLETON_MODEL => $code->() };
}

sub assume_constraint {
	my ($title, %args) = @_;

	my $constraint = $args{constraint}
		// _deduce_undef ($SINGLETON_TESTING_CONSTRAINT)
		// die q (No constraint specified and none found in context)
		;

	it $title
		=> got    { $constraint->check ($args{value}); }
		=> expect => $args{expect} // expect_true
		;
}


sub fixture {
	return fixture_root ()->child (@_);
}

sub fixture_root {
	return test_root->child (q (fixture));
}

sub model () {
	_deduce_undef ($SINGLETON_MODEL)
		// & model_dummy
		;
}

sub model_dummy {
	state $model = bless {}, HPB::Tech::Test::Giacom::Model::;
}

sub test_root {
	return Path::Tiny::->new (__FILE__)->parent;
}

sub testing_constraint (&) {
	my ($code) = @_;

	proclaim $SINGLETON_TESTING_CONSTRAINT => $code->();
}

1;

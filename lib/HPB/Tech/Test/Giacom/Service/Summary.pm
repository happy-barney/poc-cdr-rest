
use v5.14;
use warnings;

use Syntax::Construct q (package-block);

package HPB::Tech::Test::Giacom::Service::Summary v1.0.0 {
	use Moo;

	use PerlX::Maybe;

	use namespace::clean;

	BEGIN {
		extends q (HPB::Tech::Test::Giacom::Service);
	}

	sub execute {
		my ($self, %args) = @_;

		my $time_from = $self->ensure_valid_time_from (\ %args);
		my $time_to   = $self->ensure_valid_time_to   (\ %args);

		return { count => 0, duration => 0 }
			if $time_from == $time_to
			;

		return $self->model->cdr_summary (
			time_from => $time_from,
			time_to   => $time_to,
			maybe type => $args{type},
		);
	}

	1;
}

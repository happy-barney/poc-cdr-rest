
use v5.14;
use warnings;

use Syntax::Construct q (package-block);

package HPB::Tech::Test::Giacom::Service::Show_Expensive_Calls v1.0.0 {
	use Moo;

	use PerlX::Maybe qw (maybe);

	use namespace::clean;

	BEGIN {
		extends q (HPB::Tech::Test::Giacom::Service);
	}

	sub execute {
		my ($self, %args) = @_;

		my $limit     = $self->ensure_required_argument (limit => \ %args);
		my $caller_id = $self->ensure_required_argument (caller_id => \ %args);
		my $time_from = $self->ensure_valid_time_from (\ %args);
		my $time_to   = $self->ensure_valid_time_to   (\ %args);

		return [ ]
			if $time_from == $time_to
			;

		return [
			map {
				$self->format_cdr_record ($_)
			}
			$self->model->list_expensive_calls (
				limit     => $limit,
				caller_id => $caller_id,
				time_from => $time_from,
				time_to   => $time_to,
				maybe type => $args{type},
			)
		];
	}

	1;
}

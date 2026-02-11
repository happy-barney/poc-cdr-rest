
use v5.14;
use warnings;

use Syntax::Construct q (package-block);

package HPB::Tech::Test::Giacom::Service v1.0.0 {
	use Moo;

	use Scalar::Util qw (blessed);

	use Types::Standard qw (InstanceOf);

	use HPB::Tech::Test::Giacom::Model;

	use namespace::clean;

	BEGIN {
		has max_time_period_days
			=> is       => ro
			=> lazy     => 1
			=> default  => sub { 31 }
			;

		has max_time_period_seconds
			=> is       => ro
			=> lazy     => 1
			=> default  => sub { $_[0]->max_time_period_days * 86_400 }
			=> init_arg => undef
			;

		has model
			=> is       => ro
			=> isa      => InstanceOf [HPB::Tech::Test::Giacom::Model::]
			=> required => 1
			;
	}

	sub ensure_required_argument {
		my ($self, $name, $arguments) = @_;

		return $arguments->{$name}
			// die [ required_argument => $name ]
			;
	}

	sub ensure_required_epoch {
		my ($self, $name, $arguments) = @_;

		my $value = $self->ensure_required_argument ($name, $arguments);
		$value = $value->epoch
			if blessed ($value)
			;

		return $value;
	}

	sub ensure_valid_time_from {
		my ($self, $arguments) = @_;

		return $self->ensure_required_epoch (time_from => $arguments);
	}

	sub ensure_valid_time_to {
		my ($self, $arguments) = @_;

		my $time_from = $self->ensure_required_epoch (time_from => $arguments);
		my $time_to   = $self->ensure_required_epoch (time_to   => $arguments);

		return $time_from
			if $time_from > $time_to
			;

		my $max_time_to = $time_from + $self->max_time_period_seconds;

		$time_to = $max_time_to
			if $time_to > $max_time_to
			;

		return $time_to;
	}

	sub format_cdr_record {
		my ($self, $record) = @_;

		return
			unless $record
			;

		return +{
			call_date     => Time::Piece::->new ($record->{call_date}),
			call_finished => Time::Piece::->new ($record->{call_finished}),
			call_started  => Time::Piece::->new ($record->{call_started}),
			caller_id     => $record->{caller_id},
			cost          => $record->{cost},
			currency      => $record->{currency},
			duration      => $record->{duration},
			recipient     => $record->{recipient},
			reference     => $record->{reference},
			type          => $record->{type},
		};
	}

	1;
}

__END__

=pod

=encoding utf8

=head1 NAME

HPB::Tech::Test::Giacom::Service - base class for services

=head1 SYNOPSIS

    HPB::Tech::Test::Giacom::Service::->new (
        model => $model,
    );

=head1 DESCRIPTION

C<Service> represents C<C> (C<Controller>) from C<MVC> pattern.

=head1 METHODS

=head1 AUTHOR

Branislav Zahradník

=cut

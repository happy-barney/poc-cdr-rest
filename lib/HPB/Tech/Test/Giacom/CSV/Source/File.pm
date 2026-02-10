
use v5.14;
use warnings;

use Syntax::Construct q (package-block);

package HPB::Tech::Test::Giacom::CSV::Source::File v1.0.0 {
	use Moo;

	use Path::Tiny ();
	use Types::Standard qw (InstanceOf);

	use namespace::clean;

	BEGIN {
		extends q (HPB::Tech::Test::Giacom::CSV::Source);

		has path
			=> is       => ro
			=> isa      => InstanceOf [Path::Tiny::]
			=> required => 1
			;

		has fh
			=> is      => ro
			=> lazy    => 1
			=> builder => q (_build_fh)
			;
	}

	sub _build_fh {
		my ($self) = @_;

		return $self->path->openr_utf8;
	}

	sub next_line {
		my ($self) = @_;

		my $fh   = $self->fh;
		my $line = <$fh>;

		return undef
			unless defined $line
			;

		return $line;
	}

	__PACKAGE__;
}

__END__

=pod

=encoding utf8

=head1 NAME

HPB::Tech::Test::Giacom::CSV::Source::File - CSV source from file

=head1 SYNOPSIS

    my $source = HPB::Tech::Test::Giacom::CSV::Source::File::->new (
        path => Path::Tiny::->new (q (data.csv)),
    );

    while (defined (my $line = $source->next_line)) {
        say $line;
    }

=head1 DESCRIPTION

CSV source that reads lines from a file.

=head1 METHODS

=head2 new

    my $source = HPB::Tech::Test::Giacom::CSV::Source::File::->new (
        path => $path_tiny_object,
    );

Creates new CSV source instance from file path.

=head2 next_line

    my $line = $source->next_line;

Returns next line, or C<undef> when no more lines available.

=head1 AUTHOR

Branislav Zahradník

=cut

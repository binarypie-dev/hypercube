# NOTE: This package requires "Enable internet access during builds" in COPR settings
# because go needs to download dependencies

%global debug_package %{nil}

Name:           lazygit
Version:        0.69.0
Release:        1%{?dist}
Summary:        Simple terminal UI for git commands

License:        MIT
URL:            https://github.com/jesseduffield/lazygit
Source0:        %{url}/archive/v%{version}/%{name}-%{version}.tar.gz

BuildRequires:  golang >= 1.21
BuildRequires:  git

%description
A simple terminal UI for git commands. Lazygit makes it easier to add files,
resolve merge conflicts, checkout recent branches, scroll through logs/diffs
and more. It's designed to make git less painful.

%prep
%autosetup -n %{name}-%{version}

%build
# go.mod can require a newer Go than Fedora ships; let go fetch that toolchain
export GOTOOLCHAIN=auto
go build -ldflags "-X main.version=%{version}" -o %{name}

%install
install -Dpm 0755 %{name} %{buildroot}%{_bindir}/%{name}

%files
%license LICENSE
%doc README.md
%{_bindir}/%{name}

%changelog
* Sat Dec 26 2026 Hypercube <hypercube@binarypie.dev> - 0.69.0-1
- Update to 0.69.0
- Allow Go to download the toolchain required by go.mod (1.27)
* Sun Nov 08 2026 Hypercube <hypercube@binarypie.dev> - 0.66.3-1
- Update to 0.66.3
* Sat Oct 17 2026 Hypercube <hypercube@binarypie.dev> - 0.66.2-1
- Update to 0.66.2
* Thu Jul 16 2026 Hypercube <hypercube@binarypie.dev> - 0.63.1-1
- Update to 0.63.1
* Sun Jul 05 2026 Hypercube <hypercube@binarypie.dev> - 0.63.0-1
- Update to 0.63.0
* Thu Jun 04 2026 Hypercube <hypercube@binarypie.dev> - 0.62.2-1
- Update to 0.62.2
* Tue Apr 14 2026 Hypercube <hypercube@binarypie.dev> - 0.61.1-1
- Update to 0.61.1
* Sun Feb 08 2026 Hypercube <hypercube@binarypie.dev> - 0.59.0-1
- Update to 0.59.0
* Thu Jan 15 2026 Hypercube <hypercube@binarypie.dev> - 0.58.1-1
- Update to 0.58.1
* Mon Dec 16 2024 Hypercube <hypercube@binarypie.dev> - 0.57.0-1
- Initial package for Hypercube

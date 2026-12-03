defmodule PublicProjects.DeutschlandKrankenversichertennummer do
  @moduledoc ~S"""
  Validates the Health Insurance Number (KVNR) of Germany (Krankenversichertennummer (KVNR)).

  Lifelong federal health-insurance identifier: one random uppercase letter followed by eight
  random digits and a Luhn check digit, carried on the electronic health card (elektronische
  Gesundheitskarte, eGK).

  An upper-case letter, eight digits and a check digit. The letter is read as its two-digit place
  in the alphabet (A is 01), the ten digits are multiplied by 1 2 1 2 ..., each product's digits
  are added, and the sum modulo 10 is the check digit.

  The rules are tried in order and the first one broken is reported:

  * `:characters`: a character outside the identifier's alphabet, such as a letter where only
    digits belong, a lower-case letter, or a symbol.
  * `:length`: too few or too many characters once separators are removed.
  * `:structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block,
    a region code that does not exist, or a serial that is never issued.
  * `:checksum`: the check digit or check letter does not match the rest of the number, which
    usually means a typing mistake.

  Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
  that passes is well formed; it does not prove that the identifier was issued.

  ## Examples

      iex> PublicProjects.DeutschlandKrankenversichertennummer.validate("A123456780")
      :ok
      iex> PublicProjects.DeutschlandKrankenversichertennummer.validate("§123456780")
      {:error, :characters}
      iex> PublicProjects.DeutschlandKrankenversichertennummer.compact("A123456780")
      "A123456780"

  This module is the Elixir twin of the Rust crate `deutschland-krankenversichertennummer`: same
  rules, same error kinds, same worked examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A Health Insurance Number (KVNR) (Germany) that has passed `validate/1`, held in its compact
  form. Make one with `parse/1` or `parse!/1`; two spellings of one identifier give equal structs.
  """
  @type t :: %__MODULE__{value: String.t()}

  @typedoc """
  Why an identifier failed validation: which rule it broke. The kinds are the same in every
  identifier package of this family, and match the Rust crates' `Error` variants:

  * `:characters`: Characters that cannot appear in this identifier. For this identifier: a
    character outside the identifier's alphabet, such as a letter where only digits belong, a
    lower-case letter, or a symbol.
  * `:length`: The wrong number of characters. For this identifier: too few or too many characters
    once separators are removed.
  * `:checksum`: The check digit or check letter does not match. For this identifier: the check
    digit or check letter does not match the rest of the number, which usually means a typing
    mistake.
  * `:date`: An embedded date of birth that is not a real calendar date. Never reported by this
    identifier; it exists so that every identifier package has the same error kinds.
  * `:structure`: Another structural rule of the scheme (an unassigned prefix, a reserved block,
    an impossible serial). For this identifier: a rule of the scheme is broken, such as an
    unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
    never issued.
  """
  @type kind :: :characters | :length | :checksum | :date | :structure

  defmodule Error do
    @moduledoc """
    Raised by `PublicProjects.DeutschlandKrankenversichertennummer.parse!/1` when a value fails
    validation. The `:kind` field is the rule broken; the message is
    `PublicProjects.DeutschlandKrankenversichertennummer.describe(kind)` and never contains any
    part of the input, so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.DeutschlandKrankenversichertennummer.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}),
      do: PublicProjects.DeutschlandKrankenversichertennummer.describe(kind)
  end

  @doc ~S"""
  Validates a Health Insurance Number (KVNR) (Germany). The value is first reduced to its compact
  form; the rules then run in order and the first one broken is returned as `{:error, kind}`.
  Returns `:ok` when every rule passes. A passing value is well formed; it is not proof that the
  identifier was issued.

  ## Examples

      iex> PublicProjects.DeutschlandKrankenversichertennummer.validate("A123456780")
      :ok
      iex> PublicProjects.DeutschlandKrankenversichertennummer.validate("§123456780")
      {:error, :characters}
  """
  @spec validate(String.t()) :: :ok | {:error, kind()}
  def validate(value) when is_binary(value) do
    # Separators are removed first, then the identifier's own rules run on what remains.
    validate_compact(compact_unchecked(value))
  end

  @doc ~S"""
  Returns `true` when `validate/1` accepts the identifier.

  ## Examples

      iex> PublicProjects.DeutschlandKrankenversichertennummer.valid?("A123456780")
      true
      iex> PublicProjects.DeutschlandKrankenversichertennummer.valid?("")
      false
  """
  @spec valid?(String.t()) :: boolean()
  def valid?(value) when is_binary(value), do: validate(value) == :ok

  @doc ~S"""
  Returns the form that is validated and stored. The identifier with its separators (space, dot,
  dash, slash) removed; nothing else is touched. It never fails: validation, not normalization,
  decides whether a value is acceptable. Applying it twice gives the same result as applying it
  once.

  ## Examples

      iex> PublicProjects.DeutschlandKrankenversichertennummer.compact("A123456780")
      "A123456780"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.DeutschlandKrankenversichertennummer.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.DeutschlandKrankenversichertennummer` struct.

  ## Examples

      iex> PublicProjects.DeutschlandKrankenversichertennummer.parse("A123456780")
      {:ok, %PublicProjects.DeutschlandKrankenversichertennummer{value: "A123456780"}}
      iex> PublicProjects.DeutschlandKrankenversichertennummer.parse("§123456780")
      {:error, :characters}
  """
  @spec parse(String.t()) :: {:ok, t()} | {:error, kind()}
  def parse(value) when is_binary(value) do
    case validate(value) do
      :ok -> {:ok, %__MODULE__{value: compact_unchecked(value)}}
      {:error, kind} -> {:error, kind}
    end
  end

  @doc ~S"""
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.DeutschlandKrankenversichertennummer.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.DeutschlandKrankenversichertennummer.parse!("A123456780"))
      "A123456780"
      iex> PublicProjects.DeutschlandKrankenversichertennummer.parse!("§123456780")
      ** (PublicProjects.DeutschlandKrankenversichertennummer.Error) characters that cannot appear in this identifier
  """
  @spec parse!(String.t()) :: t()
  def parse!(value) when is_binary(value) do
    case parse(value) do
      {:ok, id} -> id
      {:error, kind} -> raise Error, kind: kind
    end
  end

  defimpl String.Chars do
    def to_string(%{value: value}), do: value
  end

  # -------------------------------------------------------------------------------------------
  # The validator. It receives the compact form and applies the scheme's rules in order,
  # returning the first rule broken as {:error, kind}, or :ok when every rule passes. It
  # returns exactly what the Rust crate's validator returns for the same input.

  defp validate_compact(s) do
    cond do
      # Only digits and upper-case letters may appear (else Characters).
      not is_upper_alnum(s) ->
        {:error, :characters}

      # Always ten characters (else Length).
      byte_size(s) != 10 ->
        {:error, :length}

      # Layout: position 1 a letter, positions 2-9 the serial, position 10 the check digit.
      # A letter elsewhere or a digit in front is Structure.
      :binary.at(s, 0) not in ?A..?Z or not is_digits(binary_part(s, 1, 9)) ->
        {:error, :structure}

      true ->
        # The letter's place in the alphabet, 1 (A) to 26 (Z).
        position = :binary.at(s, 0) - ?A + 1
        # Write that place as two digits (A becomes 0 1, Z becomes 2 6) ...
        # ... followed by the eight serial digits, giving the ten digits that are checked.
        digits = [div(position, 10), rem(position, 10)] ++ digits_of(binary_part(s, 1, 8))
        # Multiply the ten digits by 1, 2, 1, 2, ... and add the digits of each product (so a
        # doubled 7 = 14 contributes 1 + 4 = 5), as in the Luhn scheme.
        sum =
          digits
          |> Enum.with_index()
          |> Enum.map(fn {n, i} ->
            product = n * if(rem(i, 2) == 0, do: 1, else: 2)
            div(product, 10) + rem(product, 10)
          end)
          |> Enum.sum()

        # The last digit of the sum is the check digit in position 10 (else Checksum).
        if rem(sum, 10) == :binary.at(s, 9) - ?0, do: :ok, else: {:error, :checksum}
    end
  end

  # Removes separators; see compact/1.
  defp compact_unchecked(value) do
    strip_separators(value)
  end

  # -------------------------------------------------------------------------------------------
  # Private helpers. Each identifier package carries its own copy of the helpers it uses, so
  # the packages share no code and have no dependencies.

  # The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
  # The separators are ASCII, so working on bytes leaves every multi-byte character intact.
  defp strip_separators(value) do
    for <<b <- value>>, b not in [?\s, ?., ?-, ?/], into: "", do: <<b>>
  end

  # True when `s` is non-empty and every byte is an ASCII digit.
  defp is_digits(s) do
    s != "" and Enum.all?(:binary.bin_to_list(s), &(&1 in ?0..?9))
  end

  # True when `s` is non-empty and every byte is an ASCII digit or upper-case letter.
  defp is_upper_alnum(s) do
    s != "" and Enum.all?(:binary.bin_to_list(s), &(&1 in ?0..?9 or &1 in ?A..?Z))
  end

  # The value of each byte of an all-digit string, as a list.
  defp digits_of(s) do
    for <<b <- s>>, do: rem(b + 208, 256)
  end
end

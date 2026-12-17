# ==== deutschland-krankenversichertennummer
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
# TESTS
test "covers worked cases" do
  expect("0123456780", :structure)
end

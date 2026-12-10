//  MIT License
//
//  Copyright (c) 2023 p-x9
//
//  Permission is hereby granted, free of charge, to any person obtaining a copy
//  of this software and associated documentation files (the "Software"), to deal
//  in the Software without restriction, including without limitation the rights
//  to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
//  copies of the Software, and to permit persons to whom the Software is
//  furnished to do so, subject to the following conditions:
//
//  The above copyright notice and this permission notice shall be included in all
//  copies or substantial portions of the Software.
//
//  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
//  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
//  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
//  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
//  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
//  OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
//  SOFTWARE.

import SwiftSyntax
import SwiftSyntaxBuilder

extension TypeSyntax {
	var isOptional: Bool {
		if self.is(OptionalTypeSyntax.self) || self.is(ImplicitlyUnwrappedOptionalTypeSyntax.self) {
			return true
		}
		if
			let simpleType = self.as(IdentifierTypeSyntax.self),
			simpleType.name.trimmed.text == "Optional"
		{
			return true
		}
		return false
	}

	/// The type, with an optional `any` or `some` type written as `(any P)?` or `(any P)!`.
	///
	/// Swift reads `any P?` as `(any P)?`, as does swift-syntax 604 and later, but earlier swift-syntax versions read it
	/// as `any (P?)`. Both readings become the parenthesized form, which every swift-syntax version reads as optional.
	var parenthesizingOptionalExistential: TypeSyntax {
		let type = trimmed

		if
			let existential = type.as(SomeOrAnyTypeSyntax.self),
			let optional = existential.constraint.as(OptionalTypeSyntax.self)
		{
			return TypeSyntax(OptionalTypeSyntax(
				wrappedType: existential.with(\.constraint, optional.wrappedType).parenthesized,
			))
		}

		if
			let existential = type.as(SomeOrAnyTypeSyntax.self),
			let optional = existential.constraint.as(ImplicitlyUnwrappedOptionalTypeSyntax.self)
		{
			return TypeSyntax(ImplicitlyUnwrappedOptionalTypeSyntax(
				wrappedType: existential.with(\.constraint, optional.wrappedType).parenthesized,
			))
		}

		if
			let optional = type.as(OptionalTypeSyntax.self),
			let existential = optional.wrappedType.as(SomeOrAnyTypeSyntax.self)
		{
			return TypeSyntax(optional.with(\.wrappedType, existential.parenthesized))
		}

		if
			let optional = type.as(ImplicitlyUnwrappedOptionalTypeSyntax.self),
			let existential = optional.wrappedType.as(SomeOrAnyTypeSyntax.self)
		{
			return TypeSyntax(optional.with(\.wrappedType, existential.parenthesized))
		}

		return type
	}
}

extension SomeOrAnyTypeSyntax {
	fileprivate var parenthesized: TypeSyntax {
		TypeSyntax(TupleTypeSyntax(elements: [TupleTypeElementSyntax(type: self)]))
	}
}

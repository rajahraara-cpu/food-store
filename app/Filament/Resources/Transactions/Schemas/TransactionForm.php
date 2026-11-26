<?php

namespace App\Filament\Resources\Transactions\Schemas;

use Filament\Infolists\Components\ImageEntry;
use Filament\Infolists\Components\RepeatableEntry;
use Filament\Infolists\Components\TextEntry;
use Filament\Schemas\Components\Grid;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Support\Enums\TextSize;

class TransactionForm
{
    public static function configure(Schema $schema): Schema
    {
        return $schema
            ->components([

                // General Information
                Section::make()
                    ->columnSpanFull()
                    ->columns(3)
                    ->schema([
                        TextEntry::make('invoice')
                            ->label('Invoice'),

                        TextEntry::make('status')
                            ->badge()
                            ->color(fn (string $state): string => match ($state) {
                                'pending' => 'warning',
                                'success' => 'success',
                                'expired' => 'gray',
                                'failed'  => 'danger',
                                default   => 'gray',
                            }),

                        TextEntry::make('created_at')
                            ->label('Created At'),
                    ]),

                // Customer Information
                Section::make()
                    ->columnSpanFull()
                    ->columns(3)
                    ->schema([
                        TextEntry::make('customer.name')
                            ->label('Customer Name'),

                        TextEntry::make('customer.email')
                            ->label('Email Address'),

                        TextEntry::make('address')
                            ->label('Address'),
                    ]),

                // Ongkos Kirim
                Section::make()
                    ->columnSpanFull()
                    ->columns(3)
                    ->schema([
                        TextEntry::make('shipping.shipping_courier')
                            ->label('Jasa Kirim'),

                        TextEntry::make('shipping.shipping_service')
                            ->label('Layanan Kirim'),

                        TextEntry::make('shipping.shipping_cost')
                            ->label('Ongkos Kirim')
                            ->numeric(decimalPlaces: 0)
                            ->money('IDR', locale: 'id'),
                    ]),

                // Transaction Details
                Section::make()
                    ->columnSpanFull()
                    ->schema([
                        RepeatableEntry::make('transactionDetails')
                            ->label('Items Details')
                            ->columns(4)
                            ->schema([
                                ImageEntry::make('product.image')
                                    ->label('Product Image')
                                    ->disk('public')
                                    ->circular()
                                    ->imageWidth(100)
                                    ->imageHeight(100),

                                TextEntry::make('product.title')
                                    ->label('Product Name'),

                                TextEntry::make('qty')
                                    ->label('Quantity'),

                                TextEntry::make('price')
                                    ->label('Price')
                                    ->numeric(decimalPlaces: 0)
                                    ->money('IDR', locale: 'id'),
                            ]),
                    ]),

                // Grand Total
                Section::make()
                    ->columnSpanFull()
                    ->schema([
                        Grid::make(1)
                            ->schema([
                                TextEntry::make('total')
                                    ->label('Grand Total')
                                    ->numeric(decimalPlaces: 0)
                                    ->money('IDR', locale: 'id')
                                    ->size(TextSize::Large)
                                    ->color('primary'),
                            ]),
                    ]),
            ]);
    }
}
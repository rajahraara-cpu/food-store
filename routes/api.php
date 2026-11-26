<?php

use App\Http\Controllers\Api\Customer\LoginController;
use App\Http\Controllers\Api\Customer\LogoutController;
use App\Http\Controllers\Api\Customer\MyOrderController;
use App\Http\Controllers\Api\Customer\MyProfileController;
use App\Http\Controllers\Api\Customer\RatingController;
use App\Http\Controllers\Api\Customer\RegisterController;
use App\Http\Controllers\Api\Public\CallbackController;
use App\Http\Controllers\Api\Public\CartController;
use App\Http\Controllers\Api\Public\CategoryController;
use App\Http\Controllers\Api\Public\CheckoutController;
use App\Http\Controllers\Api\Public\ProductController;
use App\Http\Controllers\Api\Public\RajaOngkirController;
use App\Http\Controllers\Api\Public\SliderController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

//route group customer
Route::group(['prefix' => 'customer'], function () {

    /**
     * route "/register"
     * @method "POST"
     */
    Route::post('/register', RegisterController::class)->name('customer.register');

    /**
     * route "/login"
     * @method "POST"
     */
    Route::post('/login', LoginController::class)->name('customer.login');

    /**
     * route "/logout"
     * @method "POST"
     */
    Route::post('/logout', LogoutController::class)->name('customer.logout');

    /**
     * route "/my-orders"
     * @method "GET"
     */
    Route::get('/my-orders', [MyOrderController::class, 'index'])->name('customer.my-orders');

    /**
     * route "/my-orders/{snap_token}"
     * @method "GET"
     */
    Route::get('/my-orders/{snap_token}', [MyOrderController::class, 'show'])->name('customer.my-orders.show');

    /**
     * route "/my-profile"
     * @method "GET"
     */
    Route::get('/my-profile', [MyProfileController::class, 'index'])->name('customer.my-profile');

    /**
     * route "/my-profile"
     * @method "POST"
     */
    Route::post('/my-profile', [MyProfileController::class, 'update'])->name('customer.my-profile.update');

    /**
     * route "/rating"
     * @method "POST"
     */
    Route::post('/rating', RatingController::class)->name('customer.rating');

});

//route group public
Route::group(['prefix' => 'public'], function () {

    /**
     * route "/sliders"
     * @method "GET"
     */
    Route::get('/sliders', SliderController::class)->name('public.sliders');

    /**
     * route "/categories"
     * @method "GET"
     */
    Route::get('/categories', [CategoryController::class, 'index'])->name('public.categories.index');

    /**
     * route "/categories/{slug}"
     * @method "GET"
     */
    Route::get('/categories/{slug}', [CategoryController::class, 'show'])->name('public.categories.show');

    /**
     * route "/products"
     * @method "GET"
     */
    Route::get('/products', [ProductController::class, 'index'])->name('public.products.index');

    /**
     * route "/products/popular"
     * @method "GET"
     */
    Route::get('/products/popular', [ProductController::class, 'productPopular'])->name('public.products.popular');

    /**
     * route "/products/{slug}"
     * @method "GET"
     */
    Route::get('/products/{slug}', [ProductController::class, 'show'])->name('public.products.show');

    /**
     * route "/carts"
     * @method "GET"
     */
    Route::get('/carts', [CartController::class, 'index'])->name('public.carts.index');

    /**
     * route "/carts"
     * @method "POST"
     */
    Route::post('/carts', [CartController::class, 'store'])->name('public.carts.store');

    /**
     * route "/carts/increment"
     * @method "POST"
     */
    Route::post('/carts/increment', [CartController::class, 'IncrementCart'])->name('public.carts.increment');

    /**
     * route "/carts/decrement"
     * @method "POST"
     */
    Route::post('/carts/decrement', [CartController::class, 'DecrementCart'])->name('public.carts.decrement');

    /**
     * route "/carts/{id}"
     * @method "DELETE"
     */
    Route::delete('/carts/{id}', [CartController::class, 'destroy'])->name('public.carts.destroy');

    /**
     * route "/rajaongkir/search"
     * @method "GET"
     */
    Route::get('/rajaongkir/search', [RajaOngkirController::class, 'searchDestination'])->name('public.rajaongkir.search');

    /**
     * route "/rajaongkir/check-ongkir"
     * @method "POST"
     */
    Route::post('/rajaongkir/check-ongkir', [RajaOngkirController::class, 'checkOngkir'])->name('public.rajaongkir.check-ongkir');

    /**
     * route "/checkout"
     * @method "POST"
     */
    Route::post('/checkout', [CheckoutController::class, 'store'])->name('public.checkout.store');

    /**
     * route "/callback"
     * @method "POST"
     */
    Route::post('/callback', CallbackController::class)->name('public.callback');

});

Route::get('/user', function (Request $request) {
    return $request->user();
})->middleware('auth:sanctum');
<?php

namespace App\Providers;

use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        //
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        if (class_exists('Yajra\Oci8\Oci8ServiceProvider')) {
            $this->app->register(\Yajra\Oci8\Oci8ServiceProvider::class);
        }
    }
}

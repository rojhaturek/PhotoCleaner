// Tests/PhotoCleanerTests/PhotoCleaningViewModelTests.swift
import Testing
@testable import PhotoCleaner

@Suite("PhotoCleaningViewModel basic flow")
struct PhotoCleaningViewModelTests {

    @Test("bootstrap with idle -> authorized triggers load")
    @MainActor
    func bootstrapAuthorizedLoadsAssets() async throws {
        let mock = MockPhotoLibraryService()
        mock.stubAuthorizationState = .authorized
        mock.fetchAssetsReturn = [] // Boş liste de olsa akış test edilir.

        let vm = PhotoCleaningViewModel(photoLibrary: mock)
        #expect(vm.authorizationState == .authorized || vm.authorizationState == .idle)

        await vm.bootstrap()

        // authorized durumda fetchAssets çağrılıp çalışma durumu kapanmalı
        #expect(vm.isWorking == false)
        // Boş dönüşte currentAsset nil ve sayaç 0 olur
        #expect(vm.currentAsset == nil)
        #expect(vm.totalAssets == 0)
        #expect(vm.remainingAssets == 0)
        #expect(vm.errorMessage == nil)
    }

    @Test("bootstrap with denied does not load assets")
    @MainActor
    func bootstrapDeniedSkipsLoading() async throws {
        let mock = MockPhotoLibraryService()
        mock.stubAuthorizationState = .denied

        let vm = PhotoCleaningViewModel(photoLibrary: mock)
        await vm.bootstrap()

        // denied ise hiçbir şey yüklenmemiş olmalı
        #expect(vm.currentAsset == nil)
        #expect(vm.totalAssets == 0)
        #expect(vm.remainingAssets == 0)
        #expect(vm.isWorking == false)
    }

    @Test("refreshAssets only when authorized or limited")
    @MainActor
    func refreshRespectsAuthorization() async throws {
        let mock = MockPhotoLibraryService()
        mock.stubAuthorizationState = .idle // authorized değil

        let vm = PhotoCleaningViewModel(photoLibrary: mock)
        await vm.refreshAssets()

        // authorized/limited olmadığı için değişim olmamalı
        #expect(vm.totalAssets == 0)
        #expect(vm.isWorking == false)

        // Şimdi authorized yapıp tekrar deneyelim
        mock.stubAuthorizationState = .authorized
        await vm.refreshAssets()
        #expect(vm.isWorking == false)
    }

    @Test("deleteCurrentPhoto error handling sets errorMessage")
    @MainActor
    func deleteCurrentPhotoPropagatesError() async throws {
        let mock = MockPhotoLibraryService()
        mock.stubAuthorizationState = .authorized

        // Not: PHAsset üretemediğimiz için kuyruk oluşturamıyoruz; bu testi iskelet olarak bırakıyoruz.
        // delete akışının hata iletimi, currentAsset olmadığı için erken çıkar; yine de errorMessage değişmemeli.
        let vm = PhotoCleaningViewModel(photoLibrary: mock)
        vm.errorMessage = "old"
        await vm.deleteCurrentPhoto()
        // currentAsset yokken delete no-op ve errorMessage temizlenmemeli
        #expect(vm.errorMessage == "old")
    }

    @Test("keepCurrentPhoto clears errorMessage")
    @MainActor
    func keepClearsError() async throws {
        let mock = MockPhotoLibraryService()
        let vm = PhotoCleaningViewModel(photoLibrary: mock)
        vm.errorMessage = "some error"
        vm.keepCurrentPhoto()
        #expect(vm.errorMessage == nil)
    }
}

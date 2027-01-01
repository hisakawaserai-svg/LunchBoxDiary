//
//  EnvironmentValues+App.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/01.
//

import SwiftUI

extension EnvironmentValues {
    @Entry var canRotatePhoto: Bool = true
    // PhotoSourceSheetを表示する用
    @Entry var addPhotoAction: (() -> Void)? = nil
    @Entry var photoIssue: ValidationIssue? = nil
    @Entry var photoCrop: Binding<PhotoCrop> = .constant(PhotoCrop())
    @Entry var screenWidthPt: CGFloat = 0
}

//
//  ContentView.swift
//  DrawingApp
//
//  Created by Saul Herrera on 5/5/26.
//

import SwiftUI
import PencilKit

struct DrawingView: View {
    
    @State private var canvasView = PKCanvasView() // Paper to draw
    @State private var toolPicker = PKToolPicker()
    
    var body: some View {
        NavigationView {
            VStack { // pass the variables from the CanvasView Binding (parent) into our child view States
                CanvasView(canvasView: $canvasView, toolPicker: $toolPicker)
                    .navigationBarTitle("Drawing App", displayMode: .inline)
                    .navigationBarItems(
                        leading: HStack{
                            Button(action: clearCanvas){
                                // SF Symbols guide: command + shift + L
                                Label("Clear", systemImage: "trash")
                            }
                            .keyboardShortcut("k", modifiers: .command)
                        },
                        trailing: HStack (spacing: 20) {
                            Button(action: undo) {
                                Label("Undo", systemImage: "arrow.uturn.backward")
                            }
                            .keyboardShortcut("z", modifiers: .command)
                            Button(action: redo) {
                                Label("Redo", systemImage: "arrow.uturn.forward")
                            }
                            .keyboardShortcut("r", modifiers: .command)
                        }
                    )
                    .onAppear(perform: setupToolpicker)
            }
            .ignoresSafeArea(.container, edges: .bottom)
        }
        
    }
    
    private func setupToolpicker() {
            toolPicker.setVisible(true, forFirstResponder: canvasView)
            toolPicker.addObserver(canvasView)
            canvasView.becomeFirstResponder()
        }
        
    // Delete everything by assigning a new empty drawing object View.
    private func clearCanvas() {
        canvasView.drawing = PKDrawing()
    }
    
    private func undo() {
        canvasView.undoManager?.undo()
    }
    
    private func redo() {
        canvasView.undoManager?.redo()
    }
}

struct CanvasView: UIViewRepresentable {
    @Binding var canvasView : PKCanvasView
    @Binding var toolPicker : PKToolPicker
    
    func makeUIView(context: Context) -> PKCanvasView {
        // Allowing the user to draw with finger or pencil
        if #available(iOS 14.0, *) {
            canvasView.drawingPolicy = .anyInput
        } else {
            canvasView.allowsFingerDrawing = true
        }
        // wait to save the event of the drawing until the stroke is finished
        canvasView.delegate = context.coordinator
        return canvasView
    }
    
    // Update UIKit based on the state changes
    func updateUIView(_ uiView: PKCanvasView, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, PKCanvasViewDelegate {
        var parent: CanvasView
        init(_ parent: CanvasView) {
            self.parent = parent
        }
        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            print("drawing is working") //  when a
        }
    }
    
}
